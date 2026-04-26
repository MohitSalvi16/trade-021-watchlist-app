import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/market_index.dart';
import '../../../data/models/stock.dart';
import '../../../data/models/watchlist.dart';
import '../../../data/repositories/watchlist_repository.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

/// Single source of truth for watchlist screens.
///
/// Edits go through a [WatchlistState.draft] copy of the active watchlist —
/// drag/remove/rename mutate the draft only. Save commits the draft back into
/// [WatchlistState.watchlists]; cancel discards it. This keeps the Edit
/// screen's optimistic UI separate from the live list shown on the home tab.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({required WatchlistRepository repository})
    : _repository = repository,
      super(const WatchlistState()) {
    on<WatchlistRequested>(_onRequested);
    on<WatchlistTabSelected>(_onTabSelected);
    on<WatchlistEditStarted>(_onEditStarted);
    on<WatchlistStockReordered>(_onStockReordered);
    on<WatchlistStockRemoved>(_onStockRemoved);
    on<WatchlistRenamed>(_onRenamed);
    on<WatchlistEditSaved>(_onEditSaved);
    on<WatchlistEditCancelled>(_onEditCancelled);
    on<WatchlistTicked>(_onTicked);
  }

  final WatchlistRepository _repository;
  StreamSubscription<PriceTick>? _tickSub;

  @override
  Future<void> close() {
    _tickSub?.cancel();
    return super.close();
  }

  Future<void> _onRequested(
    WatchlistRequested event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(state.copyWith(status: WatchlistStatus.loading, clearError: true));
    try {
      final watchlists = await _repository.fetchWatchlists();
      final indices = await _repository.fetchMarketIndices();
      emit(
        state.copyWith(
          status: WatchlistStatus.loaded,
          watchlists: watchlists,
          marketIndices: indices,
          activeWatchlistId: watchlists.isNotEmpty ? watchlists.first.id : null,
        ),
      );
      // Subscribe once after the first successful load. Ticks are forwarded
      // back through the event pipeline so the existing on<...> handler
      // contract (and serialization guarantees) still apply.
      _tickSub ??= _repository.priceTicks().listen(
        (tick) => add(WatchlistTicked(tick)),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WatchlistStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onTabSelected(
    WatchlistTabSelected event,
    Emitter<WatchlistState> emit,
  ) {
    emit(state.copyWith(activeWatchlistId: event.watchlistId));
  }

  void _onEditStarted(
    WatchlistEditStarted event,
    Emitter<WatchlistState> emit,
  ) {
    final active = state.activeWatchlist;
    if (active == null) return;
    emit(
      state.copyWith(
        draft: active.copyWith(stocks: List<Stock>.of(active.stocks)),
      ),
    );
  }

  void _onStockReordered(
    WatchlistStockReordered event,
    Emitter<WatchlistState> emit,
  ) {
    final draft = state.draft;
    if (draft == null) return;

    final stocks = List<Stock>.of(draft.stocks);
    var newIndex = event.newIndex;
    // Flutter's ReorderableList convention: when moving an item DOWN, newIndex
    // is reported as one past the slot it lands in. Subtract to compensate.
    if (newIndex > event.oldIndex) newIndex -= 1;
    if (event.oldIndex < 0 || event.oldIndex >= stocks.length) return;
    if (newIndex < 0 || newIndex >= stocks.length) return;

    final moved = stocks.removeAt(event.oldIndex);
    stocks.insert(newIndex, moved);
    emit(state.copyWith(draft: draft.copyWith(stocks: stocks)));
  }

  void _onStockRemoved(
    WatchlistStockRemoved event,
    Emitter<WatchlistState> emit,
  ) {
    final draft = state.draft;
    if (draft == null) return;
    final stocks = draft.stocks.where((s) => s.id != event.stockId).toList();
    emit(state.copyWith(draft: draft.copyWith(stocks: stocks)));
  }

  void _onRenamed(WatchlistRenamed event, Emitter<WatchlistState> emit) {
    final draft = state.draft;
    if (draft == null) return;
    final trimmed = event.name.trim();
    if (trimmed.isEmpty) return;
    emit(state.copyWith(draft: draft.copyWith(name: trimmed)));
  }

  void _onEditSaved(WatchlistEditSaved event, Emitter<WatchlistState> emit) {
    final draft = state.draft;
    if (draft == null) return;
    final updated = state.watchlists
        .map((w) => w.id == draft.id ? draft : w)
        .toList();
    emit(state.copyWith(watchlists: updated, clearDraft: true));
  }

  void _onEditCancelled(
    WatchlistEditCancelled event,
    Emitter<WatchlistState> emit,
  ) {
    emit(state.copyWith(clearDraft: true));
  }

  /// Merges a price tick snapshot into every watchlist, the active draft (if
  /// any), and the market indices header. Order is preserved — only price
  /// fields are updated, looked up by stock/index id.
  void _onTicked(WatchlistTicked event, Emitter<WatchlistState> emit) {
    final stockUpdates = event.tick.stocks;
    final indexUpdates = event.tick.indices;

    Stock applyStock(Stock s) => stockUpdates[s.id] ?? s;

    final watchlists = state.watchlists
        .map((w) => w.copyWith(stocks: w.stocks.map(applyStock).toList()))
        .toList();

    final draft = state.draft?.copyWith(
      stocks: state.draft!.stocks.map(applyStock).toList(),
    );

    final indices = state.marketIndices
        .map((i) => indexUpdates[i.id] ?? i)
        .toList();

    emit(
      state.copyWith(
        watchlists: watchlists,
        marketIndices: indices,
        draft: draft,
      ),
    );
  }
}
