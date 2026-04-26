part of 'watchlist_bloc.dart';

enum WatchlistStatus { initial, loading, loaded, error }

final class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.watchlists = const [],
    this.marketIndices = const [],
    this.activeWatchlistId,
    this.draft,
    this.errorMessage,
  });

  final WatchlistStatus status;
  final List<Watchlist> watchlists;
  final List<MarketIndex> marketIndices;
  final String? activeWatchlistId;

  /// Working copy used while the Edit screen is open. `null` outside of
  /// editing — saving folds it back into [watchlists].
  final Watchlist? draft;
  final String? errorMessage;

  Watchlist? get activeWatchlist {
    if (activeWatchlistId == null) return null;
    for (final w in watchlists) {
      if (w.id == activeWatchlistId) return w;
    }
    return null;
  }

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<Watchlist>? watchlists,
    List<MarketIndex>? marketIndices,
    String? activeWatchlistId,
    Watchlist? draft,
    bool clearDraft = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      watchlists: watchlists ?? this.watchlists,
      marketIndices: marketIndices ?? this.marketIndices,
      activeWatchlistId: activeWatchlistId ?? this.activeWatchlistId,
      draft: clearDraft ? null : (draft ?? this.draft),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    watchlists,
    marketIndices,
    activeWatchlistId,
    draft,
    errorMessage,
  ];
}
