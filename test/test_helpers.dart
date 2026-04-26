import 'dart:async';

import 'package:trade_021_watchlist/data/models/market_index.dart';
import 'package:trade_021_watchlist/data/models/watchlist.dart';
import 'package:trade_021_watchlist/data/repositories/watchlist_repository.dart';
import 'package:trade_021_watchlist/data/sample_data.dart';

/// Shared in-memory fake for bloc + widget tests. Lets tests push price ticks
/// on demand instead of relying on a real timer.
class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository({
    List<Watchlist>? watchlists,
    List<MarketIndex>? indices,
  })  : _watchlists = watchlists ?? SampleData.watchlists,
        _indices = indices ?? SampleData.marketIndices;

  final List<Watchlist> _watchlists;
  final List<MarketIndex> _indices;
  final StreamController<PriceTick> _ticks =
      StreamController<PriceTick>.broadcast();

  @override
  Future<List<Watchlist>> fetchWatchlists() async => _watchlists;

  @override
  Future<List<MarketIndex>> fetchMarketIndices() async => _indices;

  @override
  Stream<PriceTick> priceTicks() => _ticks.stream;

  void emit(PriceTick tick) => _ticks.add(tick);

  Future<void> dispose() => _ticks.close();
}
