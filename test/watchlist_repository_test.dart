import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_watchlist/data/repositories/watchlist_repository.dart';
import 'package:trade_021_watchlist/data/sample_data.dart';

void main() {
  group('InMemoryWatchlistRepository', () {
    test('fetchWatchlists returns the seeded sample data', () async {
      const repo = InMemoryWatchlistRepository();
      final result = await repo.fetchWatchlists();
      expect(result, SampleData.watchlists);
      expect(result.first.id, 'wl_1');
      expect(result.first.stocks.length, 8);
    });

    test('fetchMarketIndices returns SENSEX and NIFTY BANK', () async {
      const repo = InMemoryWatchlistRepository();
      final indices = await repo.fetchMarketIndices();
      expect(indices.length, 2);
      expect(indices.map((i) => i.id), contains('idx_sensex'));
      expect(indices.map((i) => i.id), contains('idx_nifty_bank'));
    });

    group('priceTicks()', () {
      test('emits a tick on the configured interval', () async {
        final repo = InMemoryWatchlistRepository(
          tickInterval: const Duration(milliseconds: 30),
        );
        final tick = await repo.priceTicks().first.timeout(
          const Duration(milliseconds: 500),
        );
        expect(tick.stocks, isNotEmpty);
        expect(tick.indices, isNotEmpty);
      });

      test('keeps every instrument id present across ticks', () async {
        final repo = InMemoryWatchlistRepository(
          tickInterval: const Duration(milliseconds: 30),
        );
        final tick = await repo.priceTicks().first.timeout(
          const Duration(milliseconds: 500),
        );

        final expectedStockIds = {
          for (final w in SampleData.watchlists)
            for (final s in w.stocks) s.id,
        };
        expect(tick.stocks.keys.toSet(), expectedStockIds);

        final expectedIndexIds =
            SampleData.marketIndices.map((i) => i.id).toSet();
        expect(tick.indices.keys.toSet(), expectedIndexIds);
      });

      test('change == lastPrice - baseline (rounded) on every tick', () async {
        final repo = InMemoryWatchlistRepository(
          tickInterval: const Duration(milliseconds: 30),
        );
        // Take a couple of ticks so the random walk has actually moved.
        final ticks = await repo
            .priceTicks()
            .take(3)
            .toList()
            .timeout(const Duration(seconds: 1));

        for (final tick in ticks) {
          for (final entry in tick.stocks.entries) {
            final original = SampleData.watchlists
                .expand((w) => w.stocks)
                .firstWhere((s) => s.id == entry.key);
            // Skip instruments seeded with no live price (baseline = 0).
            if (original.lastPrice <= 0) continue;
            final baseline = original.lastPrice - original.change;
            final implied = entry.value.lastPrice - entry.value.change;
            // Within 2 cents (rounding to 2 decimals on each field).
            expect((implied - baseline).abs(), lessThanOrEqualTo(0.02),
                reason: 'baseline drifted for ${entry.value.symbol}');
          }
        }
      });

      test(
          'lastPrice actually drifts after several ticks (random walk works)',
          () async {
        final repo = InMemoryWatchlistRepository(
          tickInterval: const Duration(milliseconds: 20),
        );
        final ticks = await repo
            .priceTicks()
            .take(8)
            .toList()
            .timeout(const Duration(seconds: 1));

        final lastTick = ticks.last;
        final reliance = lastTick.stocks['nse_reliance_eq']!;
        // Original seed: 1374.00. After 8 ticks of ±0.3% the chance of
        // the price still being _exactly_ 1374.00 is astronomically small.
        expect(reliance.lastPrice, isNot(1374.00));
      });

      test('does not tick instruments seeded with zero price', () async {
        final repo = InMemoryWatchlistRepository(
          tickInterval: const Duration(milliseconds: 20),
        );
        final ticks = await repo
            .priceTicks()
            .take(5)
            .toList()
            .timeout(const Duration(seconds: 1));

        for (final tick in ticks) {
          final ce = tick.stocks['nse_reliance_sep_1880_ce']!;
          expect(ce.lastPrice, 0.0);
          expect(ce.change, 0.0);
        }
      });

      test('stops emitting after the subscription is cancelled', () async {
        final repo = InMemoryWatchlistRepository(
          tickInterval: const Duration(milliseconds: 20),
        );
        var count = 0;
        final sub = repo.priceTicks().listen((_) => count++);
        await Future<void>.delayed(const Duration(milliseconds: 80));
        await sub.cancel();
        final after = count;
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(count, after, reason: 'no ticks should arrive after cancel');
      });
    });
  });
}
