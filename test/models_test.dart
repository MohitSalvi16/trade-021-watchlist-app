import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_watchlist/data/models/exchange.dart';
import 'package:trade_021_watchlist/data/models/instrument_type.dart';
import 'package:trade_021_watchlist/data/models/market_index.dart';
import 'package:trade_021_watchlist/data/models/stock.dart';
import 'package:trade_021_watchlist/data/models/watchlist.dart';

void main() {
  const seed = Stock(
    id: 'nse_x_eq',
    symbol: 'X',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.equity,
    lastPrice: 100.0,
    change: 1.5,
    changePercent: 1.5,
  );

  group('Stock', () {
    test('value equality via Equatable', () {
      const a = Stock(
        id: 'a',
        symbol: 'A',
        exchange: Exchange.nse,
        instrumentType: InstrumentType.equity,
        lastPrice: 1,
        change: 0,
        changePercent: 0,
      );
      const b = Stock(
        id: 'a',
        symbol: 'A',
        exchange: Exchange.nse,
        instrumentType: InstrumentType.equity,
        lastPrice: 1,
        change: 0,
        changePercent: 0,
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('copyWith updates only the requested fields', () {
      final updated = seed.copyWith(lastPrice: 105, change: 6.5);
      expect(updated.lastPrice, 105);
      expect(updated.change, 6.5);
      expect(updated.symbol, 'X');
      expect(updated.id, 'nse_x_eq');
    });

    test('isPositive flips with the sign of `change`', () {
      expect(seed.isPositive, isTrue);
      expect(seed.copyWith(change: -1).isPositive, isFalse);
      // Zero is treated as positive (>=).
      expect(seed.copyWith(change: 0).isPositive, isTrue);
    });

    test('subtitle reflects exchange and instrument type for equities', () {
      expect(seed.subtitle, 'NSE | EQ');
    });

    test('subtitle is "IDX" for market indices', () {
      const niftyIt = Stock(
        id: 'idx_nifty_it',
        symbol: 'NIFTY IT',
        exchange: Exchange.idx,
        instrumentType: InstrumentType.marketIndex,
        lastPrice: 1,
        change: 0,
        changePercent: 0,
      );
      expect(niftyIt.subtitle, InstrumentType.marketIndex.label);
    });
  });

  group('Watchlist', () {
    test('copyWith updates name and stocks', () {
      const wl = Watchlist(id: 'wl', name: 'Old', stocks: []);
      final updated = wl.copyWith(name: 'New', stocks: const [seed]);
      expect(updated.name, 'New');
      expect(updated.stocks, [seed]);
      expect(updated.id, 'wl');
    });

    test('value equality', () {
      const a = Watchlist(id: 'wl', name: 'A', stocks: [seed]);
      const b = Watchlist(id: 'wl', name: 'A', stocks: [seed]);
      expect(a, equals(b));
    });
  });

  group('MarketIndex', () {
    test('value equality', () {
      const a = MarketIndex(
        id: 'i',
        name: 'X',
        exchange: Exchange.nse,
        value: 1,
        change: 0,
        changePercent: 0,
      );
      const b = MarketIndex(
        id: 'i',
        name: 'X',
        exchange: Exchange.nse,
        value: 1,
        change: 0,
        changePercent: 0,
      );
      expect(a, equals(b));
    });

    test('isPositive flips with sign of change', () {
      const positive = MarketIndex(
        id: 'i',
        name: 'X',
        exchange: Exchange.nse,
        value: 1,
        change: 1,
        changePercent: 0,
      );
      expect(positive.isPositive, isTrue);
      const negative = MarketIndex(
        id: 'i',
        name: 'X',
        exchange: Exchange.nse,
        value: 1,
        change: -1,
        changePercent: 0,
      );
      expect(negative.isPositive, isFalse);
    });
  });
}
