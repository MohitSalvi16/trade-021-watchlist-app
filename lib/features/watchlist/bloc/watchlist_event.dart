part of 'watchlist_bloc.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

/// Initial fetch of watchlists + indices.
final class WatchlistRequested extends WatchlistEvent {
  const WatchlistRequested();
}

/// Switch the active watchlist tab.
final class WatchlistTabSelected extends WatchlistEvent {
  const WatchlistTabSelected(this.watchlistId);

  final String watchlistId;

  @override
  List<Object?> get props => [watchlistId];
}

/// Begin editing the currently selected watchlist (snapshot taken).
final class WatchlistEditStarted extends WatchlistEvent {
  const WatchlistEditStarted();
}

/// Reorder a stock within the draft (edit) watchlist.
final class WatchlistStockReordered extends WatchlistEvent {
  const WatchlistStockReordered({required this.oldIndex, required this.newIndex});

  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

/// Remove a stock from the draft watchlist.
final class WatchlistStockRemoved extends WatchlistEvent {
  const WatchlistStockRemoved(this.stockId);

  final String stockId;

  @override
  List<Object?> get props => [stockId];
}

/// Rename the draft watchlist.
final class WatchlistRenamed extends WatchlistEvent {
  const WatchlistRenamed(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// Persist the draft to the active watchlist.
final class WatchlistEditSaved extends WatchlistEvent {
  const WatchlistEditSaved();
}

/// Throw away the draft.
final class WatchlistEditCancelled extends WatchlistEvent {
  const WatchlistEditCancelled();
}

/// Internal: fired by the bloc when the repository emits a new price tick.
/// Carries the latest snapshot of every instrument keyed by id so handlers
/// can fold the update into every watchlist (and the draft, if editing).
final class WatchlistTicked extends WatchlistEvent {
  const WatchlistTicked(this.tick);

  final PriceTick tick;

  @override
  List<Object?> get props => [tick];
}
