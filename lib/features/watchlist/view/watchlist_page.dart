import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../bloc/watchlist_bloc.dart';
import 'edit_watchlist_page.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/market_indices_header.dart';
import 'widgets/search_field.dart';
import 'widgets/sort_by_button.dart';
import 'widgets/stock_tile.dart';
import 'widgets/watchlist_tabs.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<WatchlistBloc, WatchlistState>(
          buildWhen: (a, b) =>
              a.status != b.status ||
              a.watchlists != b.watchlists ||
              a.marketIndices != b.marketIndices ||
              a.activeWatchlistId != b.activeWatchlistId,
          builder: (context, state) {
            if (state.status == WatchlistStatus.loading ||
                state.status == WatchlistStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == WatchlistStatus.error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load watchlist: ${state.errorMessage ?? ''}'),
                ),
              );
            }
            return _WatchlistView(state: state);
          },
        ),
      ),
      bottomNavigationBar: const WatchlistBottomNav(),
    );
  }
}

class _WatchlistView extends StatelessWidget {
  const _WatchlistView({required this.state});

  final WatchlistState state;

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final maxW = Responsive.maxContentWidth(context);
    final active = state.activeWatchlist;
    final stocks = active?.stocks ?? const [];

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MarketIndicesHeader(indices: state.marketIndices),
            const SizedBox(height: 4),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: const SearchField(),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: WatchlistTabs(
                watchlists: state.watchlists,
                activeId: state.activeWatchlistId,
                onSelected: (id) =>
                    context.read<WatchlistBloc>().add(WatchlistTabSelected(id)),
              ),
            ),
            Container(height: 0.7, color: AppColors.divider),
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SortByButton(onTap: () => _openEdit(context)),
              ),
            ),
            Expanded(
              child: stocks.isEmpty
                  ? const _EmptyWatchlist()
                  : ListView.builder(
                      key: ValueKey(active?.id),
                      itemCount: stocks.length,
                      itemBuilder: (_, i) => StockTile(stock: stocks[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEdit(BuildContext context) {
    final bloc = context.read<WatchlistBloc>();
    bloc.add(const WatchlistEditStarted());
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const EditWatchlistPage(),
        ),
      ),
    );
  }
}

class _EmptyWatchlist extends StatelessWidget {
  const _EmptyWatchlist();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'No instruments in this watchlist yet.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
