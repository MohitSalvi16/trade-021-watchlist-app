import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';

import '../models/market_index.dart';
import '../models/stock.dart';
import '../models/watchlist.dart';
import '../sample_data.dart';

/// A snapshot of latest prices for every instrument the repository knows
/// about, keyed by id. Subscribers fold this into their own state.
class PriceTick extends Equatable {
  const PriceTick({required this.stocks, required this.indices});

  final Map<String, Stock> stocks;
  final Map<String, MarketIndex> indices;

  @override
  List<Object?> get props => [stocks, indices];
}

/// Abstraction over the watchlist data source. Lets the BLoC depend on an
/// interface rather than a concrete implementation, so it can be swapped for a
/// network-backed source later without touching presentation code.
abstract class WatchlistRepository {
  Future<List<Watchlist>> fetchWatchlists();
  Future<List<MarketIndex>> fetchMarketIndices();

  /// Periodic price updates simulating a live market feed. Each event
  /// carries the latest snapshot of every instrument so the BLoC can
  /// merge them by id into watchlists and market indices.
  Stream<PriceTick> priceTicks();
}

/// In-memory implementation backed by [SampleData]. Prices are nudged on a
/// timer using a small random walk to simulate live ticks; the baseline
/// (previous close) is preserved so `change` and `changePercent` stay
/// consistent with `lastPrice` on every emit.
class InMemoryWatchlistRepository implements WatchlistRepository {
  const InMemoryWatchlistRepository({
    this.tickInterval = const Duration(milliseconds: 1500),
  });

  final Duration tickInterval;

  @override
  Future<List<Watchlist>> fetchWatchlists() async {
    return SampleData.watchlists;
  }

  @override
  Future<List<MarketIndex>> fetchMarketIndices() async {
    return SampleData.marketIndices;
  }

  @override
  Stream<PriceTick> priceTicks() {
    final random = Random();

    final stocks = <String, Stock>{};
    final stockBaselines = <String, double>{};
    for (final w in SampleData.watchlists) {
      for (final s in w.stocks) {
        stocks[s.id] = s;
        stockBaselines[s.id] = s.lastPrice - s.change;
      }
    }

    final indices = <String, MarketIndex>{};
    final indexBaselines = <String, double>{};
    for (final i in SampleData.marketIndices) {
      indices[i.id] = i;
      indexBaselines[i.id] = i.value - i.change;
    }

    Stock walkStock(Stock s) {
      // Skip instruments with no live price (e.g. illiquid options).
      if (s.lastPrice <= 0) return s;
      final baseline = stockBaselines[s.id] ?? s.lastPrice;
      // ±0.3% random walk around the current price.
      final delta = s.lastPrice * (random.nextDouble() * 0.006 - 0.003);
      final newPrice = (s.lastPrice + delta).clamp(0.01, double.infinity);
      final newChange = newPrice - baseline;
      final newPct = baseline == 0 ? 0.0 : (newChange / baseline) * 100;
      return s.copyWith(
        lastPrice: _round2(newPrice),
        change: _round2(newChange),
        changePercent: _round2(newPct),
      );
    }

    MarketIndex walkIndex(MarketIndex i) {
      final baseline = indexBaselines[i.id] ?? i.value;
      // Indices move a bit less than individual stocks (±0.2%).
      final delta = i.value * (random.nextDouble() * 0.004 - 0.002);
      final newValue = (i.value + delta).clamp(0.01, double.infinity);
      final newChange = newValue - baseline;
      final newPct = baseline == 0 ? 0.0 : (newChange / baseline) * 100;
      return MarketIndex(
        id: i.id,
        name: i.name,
        exchange: i.exchange,
        value: _round2(newValue),
        change: _round2(newChange),
        changePercent: _round2(newPct),
      );
    }

    late StreamController<PriceTick> controller;
    Timer? timer;

    void onTick(_) {
      stocks.updateAll((_, s) => walkStock(s));
      indices.updateAll((_, i) => walkIndex(i));
      controller.add(
        PriceTick(
          stocks: Map<String, Stock>.unmodifiable(stocks),
          indices: Map<String, MarketIndex>.unmodifiable(indices),
        ),
      );
    }

    controller = StreamController<PriceTick>.broadcast(
      onListen: () => timer = Timer.periodic(tickInterval, onTick),
      onCancel: () {
        timer?.cancel();
        timer = null;
      },
    );
    return controller.stream;
  }
}

double _round2(num v) => double.parse(v.toStringAsFixed(2));
