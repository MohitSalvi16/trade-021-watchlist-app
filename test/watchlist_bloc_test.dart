import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_watchlist/data/models/exchange.dart';
import 'package:trade_021_watchlist/data/models/instrument_type.dart';
import 'package:trade_021_watchlist/data/models/market_index.dart';
import 'package:trade_021_watchlist/data/models/stock.dart';
import 'package:trade_021_watchlist/data/models/watchlist.dart';
import 'package:trade_021_watchlist/data/repositories/watchlist_repository.dart';
import 'package:trade_021_watchlist/data/sample_data.dart';
import 'package:trade_021_watchlist/features/watchlist/bloc/watchlist_bloc.dart';

import 'test_helpers.dart';

/// Repository whose first call to `fetchWatchlists` throws — used to drive
/// the bloc into the error branch.
class _FailingRepository implements WatchlistRepository {
  @override
  Future<List<Watchlist>> fetchWatchlists() async {
    throw Exception('boom');
  }

  @override
  Future<List<MarketIndex>> fetchMarketIndices() async => const [];

  @override
  Stream<PriceTick> priceTicks() => const Stream<PriceTick>.empty();
}

void main() {
  group('WatchlistBloc', () {
    late FakeWatchlistRepository repo;

    setUp(() => repo = FakeWatchlistRepository());
    tearDown(() => repo.dispose());

    test('initial state is empty / initial', () {
      final bloc = WatchlistBloc(repository: repo);
      expect(bloc.state.status, WatchlistStatus.initial);
      expect(bloc.state.watchlists, isEmpty);
      expect(bloc.state.marketIndices, isEmpty);
      expect(bloc.state.activeWatchlistId, isNull);
      expect(bloc.state.draft, isNull);
      bloc.close();
    });

    group('WatchlistRequested', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'loads watchlists, indices, and selects the first watchlist',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) => bloc.add(const WatchlistRequested()),
        verify: (bloc) {
          expect(bloc.state.status, WatchlistStatus.loaded);
          expect(bloc.state.watchlists, isNotEmpty);
          expect(bloc.state.activeWatchlistId, 'wl_1');
          expect(bloc.state.marketIndices.length, 2);
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'transitions to error state when the repo throws',
        build: () => WatchlistBloc(repository: _FailingRepository()),
        act: (bloc) => bloc.add(const WatchlistRequested()),
        verify: (bloc) {
          expect(bloc.state.status, WatchlistStatus.error);
          expect(bloc.state.errorMessage, contains('boom'));
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'leaves activeWatchlistId null when there are no watchlists',
        build: () => WatchlistBloc(
          repository: FakeWatchlistRepository(watchlists: const []),
        ),
        act: (bloc) => bloc.add(const WatchlistRequested()),
        verify: (bloc) {
          expect(bloc.state.activeWatchlistId, isNull);
          expect(bloc.state.activeWatchlist, isNull);
        },
      );
    });

    group('WatchlistTabSelected', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'switches the active watchlist',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistTabSelected('wl_5'));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) => expect(bloc.state.activeWatchlistId, 'wl_5'),
      );
    });

    group('WatchlistEditStarted', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'snapshots the active watchlist into draft',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final draft = bloc.state.draft!;
          expect(draft.id, 'wl_1');
          expect(draft.stocks, bloc.state.activeWatchlist!.stocks);
          // Defensive: ensure a *copy* was taken, not the same list reference.
          expect(identical(draft.stocks, bloc.state.activeWatchlist!.stocks), isFalse);
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'is a no-op when there is no active watchlist',
        build: () => WatchlistBloc(
          repository: FakeWatchlistRepository(watchlists: const []),
        ),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) => expect(bloc.state.draft, isNull),
      );
    });

    group('WatchlistStockReordered', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'moves an item DOWN (compensates for newIndex+1 convention)',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          // RELIANCE (idx 0) → after HDFCBANK: framework reports newIndex=2.
          bloc.add(const WatchlistStockReordered(oldIndex: 0, newIndex: 2));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final stocks = bloc.state.draft!.stocks;
          expect(stocks[0].symbol, 'HDFCBANK');
          expect(stocks[1].symbol, 'RELIANCE');
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'moves an item UP',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          // ASIANPAINT (idx 2) → top.
          bloc.add(const WatchlistStockReordered(oldIndex: 2, newIndex: 0));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final stocks = bloc.state.draft!.stocks;
          expect(stocks[0].symbol, 'ASIANPAINT');
          expect(stocks[1].symbol, 'RELIANCE');
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'is a no-op when no draft exists',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistStockReordered(oldIndex: 0, newIndex: 1));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) => expect(bloc.state.draft, isNull),
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'ignores out-of-range indices',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          final before = List.of(bloc.state.draft!.stocks);
          bloc.add(const WatchlistStockReordered(oldIndex: 99, newIndex: 0));
          await Future<void>.delayed(Duration.zero);
          // Order should match `before`.
          expect(bloc.state.draft!.stocks, before);
        },
        wait: const Duration(milliseconds: 50),
      );
    });

    group('WatchlistStockRemoved', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'removes a stock by id',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistStockRemoved('nse_reliance_eq'));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final symbols = bloc.state.draft!.stocks.map((s) => s.symbol).toList();
          expect(symbols, isNot(contains('RELIANCE')));
          // Other items still present.
          expect(symbols, contains('HDFCBANK'));
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'is a no-op for an unknown id',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistStockRemoved('does_not_exist'));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          expect(
            bloc.state.draft!.stocks.length,
            SampleData.watchlists.first.stocks.length,
          );
        },
      );
    });

    group('WatchlistRenamed', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'updates the draft name (trimmed)',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistRenamed('  My List  '));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) => expect(bloc.state.draft!.name, 'My List'),
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'ignores blank input',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistRenamed('   '));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) => expect(bloc.state.draft!.name, 'Watchlist 1'),
      );
    });

    group('save / cancel', () {
      blocTest<WatchlistBloc, WatchlistState>(
        'commits the draft to the active watchlist on save and clears draft',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistStockReordered(oldIndex: 0, newIndex: 2));
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditSaved());
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          expect(bloc.state.draft, isNull);
          final active = bloc.state.activeWatchlist!;
          expect(active.stocks[0].symbol, 'HDFCBANK');
          expect(active.stocks[1].symbol, 'RELIANCE');
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'discards changes on cancel — live watchlists untouched',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistStockReordered(oldIndex: 0, newIndex: 2));
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditCancelled());
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          expect(bloc.state.draft, isNull);
          // First seed item is still RELIANCE.
          expect(bloc.state.activeWatchlist!.stocks[0].symbol, 'RELIANCE');
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'save is a no-op when there is no draft',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditSaved());
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          expect(bloc.state.draft, isNull);
          expect(bloc.state.activeWatchlist!.stocks, SampleData.watchlists.first.stocks);
        },
      );
    });

    group('WatchlistTicked', () {
      // A cheap way to build a tick that touches one stock and one index.
      PriceTick tickReplacing({Stock? stock, MarketIndex? index}) {
        return PriceTick(
          stocks: stock == null ? const {} : {stock.id: stock},
          indices: index == null ? const {} : {index.id: index},
        );
      }

      blocTest<WatchlistBloc, WatchlistState>(
        'merges new prices into every watchlist by stock id',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          final tick = tickReplacing(
            stock: const Stock(
              id: 'nse_reliance_eq',
              symbol: 'RELIANCE',
              exchange: Exchange.nse,
              instrumentType: InstrumentType.equity,
              lastPrice: 9999.99,
              change: 100,
              changePercent: 7.32,
            ),
          );
          bloc.add(WatchlistTicked(tick));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final stocks = bloc.state.activeWatchlist!.stocks;
          final reliance = stocks.firstWhere((s) => s.id == 'nse_reliance_eq');
          expect(reliance.lastPrice, 9999.99);
          expect(reliance.change, 100);
          // Other stocks untouched.
          final hdfc = stocks.firstWhere((s) => s.id == 'nse_hdfcbank_eq');
          expect(hdfc.lastPrice, 966.85);
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'preserves stock order',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          // Build a tick that touches every stock.
          final updates = {
            for (final s in bloc.state.activeWatchlist!.stocks)
              s.id: s.copyWith(lastPrice: s.lastPrice + 1),
          };
          bloc.add(WatchlistTicked(PriceTick(stocks: updates, indices: const {})));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final symbols = bloc.state.activeWatchlist!.stocks
              .map((s) => s.symbol)
              .toList();
          expect(symbols, [
            'RELIANCE',
            'HDFCBANK',
            'ASIANPAINT',
            'NIFTY IT',
            'RELIANCE SEP 1880 CE',
            'RELIANCE SEP 1370 PE',
            'MRF',
            'MRF',
          ]);
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'applies updates to the draft when an edit is in progress',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const WatchlistEditStarted());
          await Future<void>.delayed(Duration.zero);
          // Reorder so the draft and live list differ — the tick must apply
          // to the draft order, not the live order.
          bloc.add(const WatchlistStockReordered(oldIndex: 0, newIndex: 2));
          await Future<void>.delayed(Duration.zero);
          final tick = tickReplacing(
            stock: const Stock(
              id: 'nse_reliance_eq',
              symbol: 'RELIANCE',
              exchange: Exchange.nse,
              instrumentType: InstrumentType.equity,
              lastPrice: 1500,
              change: 0,
              changePercent: 0,
            ),
          );
          bloc.add(WatchlistTicked(tick));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final draft = bloc.state.draft!;
          // Order: HDFCBANK, RELIANCE, ASIANPAINT, ...
          expect(draft.stocks[0].symbol, 'HDFCBANK');
          expect(draft.stocks[1].symbol, 'RELIANCE');
          expect(draft.stocks[1].lastPrice, 1500);
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'updates market indices by id',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          final tick = tickReplacing(
            index: const MarketIndex(
              id: 'idx_sensex',
              name: 'SENSEX 18TH SEP 8...',
              exchange: Exchange.bse,
              value: 99999.99,
              change: 100,
              changePercent: 0.10,
            ),
          );
          bloc.add(WatchlistTicked(tick));
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final sensex = bloc.state.marketIndices
              .firstWhere((i) => i.id == 'idx_sensex');
          expect(sensex.value, 99999.99);
          // The other index is untouched.
          final niftyBank = bloc.state.marketIndices
              .firstWhere((i) => i.id == 'idx_nifty_bank');
          expect(niftyBank.value, 54172.85);
        },
      );

      blocTest<WatchlistBloc, WatchlistState>(
        'subscribes to the repository tick stream once after load',
        build: () => WatchlistBloc(repository: repo),
        act: (bloc) async {
          bloc.add(const WatchlistRequested());
          await Future<void>.delayed(Duration.zero);
          repo.emit(
            PriceTick(
              stocks: {
                'nse_reliance_eq': const Stock(
                  id: 'nse_reliance_eq',
                  symbol: 'RELIANCE',
                  exchange: Exchange.nse,
                  instrumentType: InstrumentType.equity,
                  lastPrice: 1234.56,
                  change: 0,
                  changePercent: 0,
                ),
              },
              indices: const {},
            ),
          );
        },
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          final reliance = bloc.state.activeWatchlist!.stocks
              .firstWhere((s) => s.id == 'nse_reliance_eq');
          expect(reliance.lastPrice, 1234.56);
        },
      );
    });

    test('close() cancels the tick subscription', () async {
      final bloc = WatchlistBloc(repository: repo);
      bloc.add(const WatchlistRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await bloc.close();
      // Emitting after close must not throw and must not crash the bloc.
      repo.emit(const PriceTick(stocks: {}, indices: {}));
      // No assertion needed — reaching here means no async error.
    });
  });
}
