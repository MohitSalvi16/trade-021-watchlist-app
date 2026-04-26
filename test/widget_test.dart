import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_watchlist/app.dart';
import 'package:trade_021_watchlist/data/models/exchange.dart';
import 'package:trade_021_watchlist/data/models/instrument_type.dart';
import 'package:trade_021_watchlist/data/models/stock.dart';
import 'package:trade_021_watchlist/data/repositories/watchlist_repository.dart';

import 'test_helpers.dart';

void main() {
  group('home screen', () {
    testWidgets('renders the Watchlist 1 tab and seeded stocks', (tester) async {
      await tester.pumpWidget(TradeApp(repository: FakeWatchlistRepository()));
      await tester.pumpAndSettle();

      expect(find.text('Watchlist 1'), findsOneWidget);
      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('HDFCBANK'), findsOneWidget);
      expect(find.text('Sort by'), findsOneWidget);
    });

    testWidgets('shows the SENSEX and NIFTY BANK header cards', (tester) async {
      await tester.pumpWidget(TradeApp(repository: FakeWatchlistRepository()));
      await tester.pumpAndSettle();

      expect(find.textContaining('SENSEX'), findsOneWidget);
      expect(find.text('NIFTY BANK'), findsOneWidget);
    });

    testWidgets('shows the empty state when an empty tab is selected', (
      tester,
    ) async {
      await tester.pumpWidget(TradeApp(repository: FakeWatchlistRepository()));
      await tester.pumpAndSettle();

      // Tap the second tab (wl_5 is seeded empty).
      await tester.tap(find.text('Watchlist 5'));
      await tester.pumpAndSettle();

      expect(
        find.text('No instruments in this watchlist yet.'),
        findsOneWidget,
      );
    });
  });

  group('edit flow', () {
    testWidgets('opens the Edit screen when Sort by is tapped', (tester) async {
      await tester.pumpWidget(TradeApp(repository: FakeWatchlistRepository()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sort by'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Watchlist 1'), findsOneWidget);
      expect(find.text('Save Watchlist'), findsOneWidget);
      expect(find.byIcon(Icons.drag_handle), findsWidgets);
    });

    testWidgets('back button discards changes — home order unchanged', (
      tester,
    ) async {
      await tester.pumpWidget(TradeApp(repository: FakeWatchlistRepository()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sort by'));
      await tester.pumpAndSettle();

      // Tap the back arrow (only IconButton with arrow_back in the Edit screen).
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Back on home — first stock is still RELIANCE.
      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('Save Watchlist'), findsNothing);
    });

    testWidgets('removing a stock and saving persists the deletion', (
      tester,
    ) async {
      await tester.pumpWidget(TradeApp(repository: FakeWatchlistRepository()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sort by'));
      await tester.pumpAndSettle();

      // Tap the first delete (trash) icon — corresponds to RELIANCE.
      final delete = find.byIcon(Icons.delete_outline).first;
      await tester.tap(delete);
      await tester.pumpAndSettle();

      // RELIANCE no longer in the draft list.
      expect(find.text('RELIANCE'), findsNothing);

      await tester.tap(find.text('Save Watchlist'));
      await tester.pumpAndSettle();

      // Back on home — RELIANCE is gone, HDFCBANK is now top.
      expect(find.text('RELIANCE'), findsNothing);
      expect(find.text('HDFCBANK'), findsOneWidget);
    });
  });

  group('live ticks', () {
    testWidgets('a price tick updates the visible price', (tester) async {
      final repo = FakeWatchlistRepository();
      addTearDown(repo.dispose);

      await tester.pumpWidget(TradeApp(repository: repo));
      await tester.pumpAndSettle();

      // Sanity: original RELIANCE price (1374.00) renders as "1,374.00".
      expect(find.text('1,374.00'), findsOneWidget);

      repo.emit(
        const PriceTick(
          stocks: {
            'nse_reliance_eq': Stock(
              id: 'nse_reliance_eq',
              symbol: 'RELIANCE',
              exchange: Exchange.nse,
              instrumentType: InstrumentType.equity,
              lastPrice: 1500.50,
              change: 122.00,
              changePercent: 8.85,
            ),
          },
          indices: {},
        ),
      );
      await tester.pumpAndSettle();

      // The tick has propagated through the bloc to the StockTile.
      expect(find.text('1,500.50'), findsOneWidget);
      expect(find.text('1,374.00'), findsNothing);
    });
  });
}
