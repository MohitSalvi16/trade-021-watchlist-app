# 021 Trade — Watchlist (Flutter + BLoC)

A Flutter implementation of the watchlist screen from the 021 Trade trading
application, built as the assignment for Diamond Hands LLP. The focus is on a
clean BLoC architecture, faithful UI, type-safe models, and a reusable widget
library.

The headline feature is **swapping the position of stocks in a watchlist** via
a long-press drag handle on the Edit screen, all driven through BLoC events.

---

## Demo

| Watchlist (home) | Edit / reorder |
| --- | --- |
| `Watchlist 1` is shown by default with the seeded instruments from the demo video. Tap **Sort by** to enter the Edit screen. | Drag the `≡` handle on any row to reorder. Trash icon removes a row. **Save Watchlist** persists; the back arrow discards. |

---

## Running the app

```bash
flutter pub get
flutter run                  # any connected device
flutter run -d chrome        # web
flutter run -d windows       # desktop
flutter test                 # unit + widget tests
flutter analyze              # static analysis (zero warnings)
flutter build web            # production web bundle
```

Tested on Flutter `3.35.x` / Dart `3.9.x`.

---

## Architecture

The app follows a **layered BLoC architecture** with a one-way data flow:

```
   UI ─ event ─▶ Bloc ─ state ─▶ UI
                  │
                  └─▶ Repository ─▶ Data source (in-memory sample data)
```

### BLoC component checklist

The assignment asks for a "correct implementation of all the required components
of BLoC". Each one lives in its own file:

| Component | File | Purpose |
|---|---|---|
| **Events** | `lib/features/watchlist/bloc/watchlist_event.dart` | `sealed class WatchlistEvent` with 8 typed subclasses (`WatchlistRequested`, `WatchlistTabSelected`, `WatchlistEditStarted`, `WatchlistStockReordered`, `WatchlistStockRemoved`, `WatchlistRenamed`, `WatchlistEditSaved`, `WatchlistEditCancelled`). |
| **States** | `lib/features/watchlist/bloc/watchlist_state.dart` | Immutable `WatchlistState` with a `WatchlistStatus` enum (`initial`, `loading`, `loaded`, `error`) plus the data fields and an optional `draft`. |
| **Bloc** | `lib/features/watchlist/bloc/watchlist_bloc.dart` | `WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState>`. Each event has a dedicated handler registered via `on<EventType>(...)`. |
| **Repository** | `lib/data/repositories/watchlist_repository.dart` | Abstract `WatchlistRepository` + `InMemoryWatchlistRepository`. The bloc depends on the abstraction so the data source can be swapped (e.g., to an HTTP client) with no UI changes. |
| **BlocProvider** | `lib/app.dart` | Injects the bloc into the widget tree once at the app root and dispatches the initial `WatchlistRequested`. |
| **BlocBuilder** | `view/watchlist_page.dart`, `view/edit_watchlist_page.dart` | Used with `buildWhen` to rebuild only the relevant subtree on state changes. |

### Why a `draft` field?

The Edit screen needs an **optimistic working copy** so a user can drag and
delete freely, then either commit the changes (Save) or discard them (back).
Mutating the live `Watchlist` directly would leak unsaved state into the home
tab. The bloc snapshots the active watchlist into `state.draft` on
`WatchlistEditStarted`, applies all edits to the draft, and folds the draft
back into `state.watchlists` only on `WatchlistEditSaved`.

### Reorder semantics

Flutter's `ReorderableListView` reports `newIndex` as **one past** the slot
the item lands in when moving downward. The bloc handles this convention in
one place (`_onStockReordered`), so widgets can dispatch the raw indices from
the framework callback without translating them.

---

## Project structure

```
lib/
├── main.dart                           # Entry point + system UI overlay
├── app.dart                            # MaterialApp + BlocProvider root
├── core/
│   ├── theme/
│   │   ├── app_colors.dart             # Color tokens (positive/negative,
│   │   │                                  text levels, dividers, etc.)
│   │   ├── app_text_styles.dart        # Typography tokens
│   │   └── app_theme.dart              # ThemeData factory
│   ├── extensions/
│   │   └── num_extensions.dart         # Indian-style number grouping
│   │                                     (1,47,625.00 — 021 Trade is an
│   │                                      Indian brokerage)
│   └── utils/
│       └── responsive.dart             # Phone / tablet / desktop helpers
├── data/
│   ├── models/
│   │   ├── exchange.dart               # NSE / BSE / IDX
│   │   ├── instrument_type.dart        # EQ / IDX / Monthly / Weekly
│   │   ├── stock.dart                  # Equatable, immutable, copyWith
│   │   ├── watchlist.dart
│   │   └── market_index.dart           # SENSEX / NIFTY BANK header card
│   ├── repositories/
│   │   └── watchlist_repository.dart   # Abstract + in-memory impl
│   └── sample_data.dart                # Seed data from the demo video
└── features/
    └── watchlist/
        ├── bloc/
        │   ├── watchlist_bloc.dart
        │   ├── watchlist_event.dart    (part)
        │   └── watchlist_state.dart    (part)
        └── view/
            ├── watchlist_page.dart     # Home screen
            ├── edit_watchlist_page.dart # Reorder / rename / remove screen
            └── widgets/
                ├── market_indices_header.dart
                ├── search_field.dart
                ├── watchlist_tabs.dart
                ├── sort_by_button.dart
                ├── stock_tile.dart
                ├── editable_stock_tile.dart
                └── bottom_nav.dart
```

### Why this structure?

* **`core/`** holds presentation-layer primitives (theme, formatters,
  responsiveness) that any feature can reach for. Nothing in `core/` knows
  about the watchlist domain.
* **`data/`** holds models and the repository contract. Models are pure value
  types — no Flutter imports — so they can be reused server-side or in tests.
* **`features/watchlist/`** is the only feature today, but the layout makes it
  trivial to add `features/orders/`, `features/portfolio/`, etc. without
  touching anything else.
* **`bloc/` ↔ `view/` split** keeps state logic in one folder and UI in another,
  so the same bloc could later drive a different presentation (e.g., a tablet
  layout or a desktop sidebar) without changes.

---

## Code-quality choices

* **Type safety.** No `dynamic`, no string-typed enums. `Exchange` and
  `InstrumentType` are real Dart enums with a `label` member. Models extend
  `Equatable` so state comparisons are correct (and `BlocBuilder` skips
  rebuilds correctly).
* **Immutability.** Every model has `copyWith`. The bloc never mutates
  collections in place — it builds new lists and emits a new state.
* **Sealed event hierarchy.** `sealed class WatchlistEvent` lets the analyzer
  flag any unhandled subtype if a new event is ever added — no string switches.
* **Reusable widgets.** Every visual unit (index card, search field, tabs,
  stock tile, editable stock tile, sort button, bottom nav) is its own widget,
  so they can be reused on other screens or themed centrally.
* **Targeted rebuilds.** `BlocBuilder.buildWhen` is used to avoid rebuilding
  the entire tree when only the draft or only the active tab changes.
* **Indian number formatting.** Prices like `1,47,625.00` follow the Indian
  numbering convention used by Indian brokerages — implemented as a
  `num` extension in `core/`.

## Responsiveness

* The home and edit screens are wrapped in a `Center` + `ConstrainedBox` that
  caps content width at 600 px (tablet) / 720 px (desktop) so the watchlist
  stays comfortable on wide screens.
* Horizontal padding scales 16 → 24 → 48 across phone / tablet / desktop via
  `Responsive.horizontalPadding`.
* `SafeArea` plus `MediaQuery.viewPaddingOf` keep the layout clear of the
  status bar and gesture inset on every device.
* `SingleChildScrollView`-free layouts use `Expanded` + `ListView.builder` to
  remain bounded at any height.

---

## Live price ticks

The repository exposes a `Stream<PriceTick>` simulating a live market feed.
A `Timer.periodic` nudges every instrument by ±0.3 % every 1.5 s using a
random walk, recomputing `change` and `changePercent` against the original
previous-close baseline so the up/down arrows and red/green colors flip
naturally. The bloc subscribes once after the initial load and re-dispatches
each emission as a `WatchlistTicked` event — so updates flow through the
same one-way pipeline as every other state change. Ticks merge into the
draft as well, so prices keep moving while you're reordering.

Swap `InMemoryWatchlistRepository` for a WebSocket-backed implementation of
`WatchlistRepository` and nothing else has to change.

---

## Tests

```
test/
├── test_helpers.dart                # Shared FakeWatchlistRepository
├── watchlist_bloc_test.dart         # Every event + edge cases
├── watchlist_repository_test.dart   # Tick stream + invariants
├── models_test.dart                 # Equality + copyWith
├── num_extensions_test.dart         # Indian number formatting
└── widget_test.dart                 # End-to-end UI flows
```

Run with `flutter test` — 53 tests, all green; `flutter analyze` reports
zero issues.

---

## Tradeoffs and what's not in scope

* The repository is in-memory only. The abstraction (`WatchlistRepository`) is
  in place so a real HTTP source can drop in later without touching the bloc.
* The Search bar, Sort button, and bottom-nav tabs other than `Watchlist` are
  static — implementing them would be out of scope for an exercise focused on
  reordering. The static look matches the demo video.
* The "Edit other watchlists" button shows a placeholder snackbar instead of
  navigating to a multi-watchlist editor.

---

## Tech stack

| Package | Why |
|---|---|
| `flutter_bloc` | Required by the assignment. State management. |
| `bloc` | Underlying primitives. |
| `equatable` | Value equality for events, states, and models. |
| `bloc_test` | Concise bloc unit tests. |
| `mocktail` | (Available — not currently needed; reserved for future repository mocks.) |

No other third-party packages — keeps the surface area small.
