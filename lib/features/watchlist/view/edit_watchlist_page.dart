import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../bloc/watchlist_bloc.dart';
import 'widgets/editable_stock_tile.dart';

/// Edit screen: drag handles to reorder stocks, trash to remove,
/// pencil to rename. Save commits the draft, back/cancel discards it.
class EditWatchlistPage extends StatelessWidget {
  const EditWatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          context.read<WatchlistBloc>().add(const WatchlistEditCancelled());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.iconDark),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          titleSpacing: 0,
          title: BlocBuilder<WatchlistBloc, WatchlistState>(
            buildWhen: (a, b) => a.draft?.name != b.draft?.name,
            builder: (_, state) => Text(
              'Edit ${state.draft?.name ?? ''}'.trim(),
              style: AppTextStyles.appBarTitle,
            ),
          ),
        ),
        body: const _EditBody(),
      ),
    );
  }
}

class _EditBody extends StatelessWidget {
  const _EditBody();

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final maxW = Responsive.maxContentWidth(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
              child: const _NameField(),
            ),
            const Expanded(child: _ReorderableStockList()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                12,
                hPad,
                8 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: const _ActionBar(),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameField extends StatefulWidget {
  const _NameField();

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final TextEditingController _ctrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    final initial = context.read<WatchlistBloc>().state.draft?.name ?? '';
    _ctrl = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _editing
                ? TextField(
                    controller: _ctrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    onSubmitted: (v) {
                      context.read<WatchlistBloc>().add(WatchlistRenamed(v));
                      setState(() => _editing = false);
                    },
                  )
                : BlocBuilder<WatchlistBloc, WatchlistState>(
                    buildWhen: (a, b) => a.draft?.name != b.draft?.name,
                    builder: (_, state) => Text(
                      state.draft?.name ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
          ),
          IconButton(
            icon: Icon(
              _editing ? Icons.check : Icons.edit_outlined,
              color: AppColors.iconDark,
              size: 20,
            ),
            onPressed: () {
              if (_editing) {
                context.read<WatchlistBloc>().add(WatchlistRenamed(_ctrl.text));
              } else {
                _ctrl.text = context.read<WatchlistBloc>().state.draft?.name ?? '';
              }
              setState(() => _editing = !_editing);
            },
          ),
        ],
      ),
    );
  }
}

class _ReorderableStockList extends StatelessWidget {
  const _ReorderableStockList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      buildWhen: (a, b) => a.draft?.stocks != b.draft?.stocks,
      builder: (context, state) {
        final stocks = state.draft?.stocks ?? const [];
        if (stocks.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'This watchlist is empty.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ),
          );
        }
        return ReorderableListView.builder(
          padding: EdgeInsets.zero,
          buildDefaultDragHandles: false,
          itemCount: stocks.length,
          proxyDecorator: _proxyDecorator,
          onReorder: (oldIndex, newIndex) {
            context.read<WatchlistBloc>().add(
              WatchlistStockReordered(oldIndex: oldIndex, newIndex: newIndex),
            );
          },
          itemBuilder: (_, i) {
            final s = stocks[i];
            return EditableStockTile(
              key: ValueKey(s.id),
              stock: s,
              dragIndex: i,
              onDelete: () => context
                  .read<WatchlistBloc>()
                  .add(WatchlistStockRemoved(s.id)),
            );
          },
        );
      },
    );
  }

  Widget _proxyDecorator(Widget child, int index, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(animation.value);
        return Material(
          elevation: 4 * t,
          color: AppColors.surface,
          shadowColor: Colors.black26,
          child: child,
        );
      },
      child: child,
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: AppColors.buttonSecondaryBorder,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Editing other watchlists is not implemented in this demo.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              'Edit other watchlists',
              style: AppTextStyles.buttonSecondary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: () {
              context.read<WatchlistBloc>().add(const WatchlistEditSaved());
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Watchlist saved'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text(
              'Save Watchlist',
              style: AppTextStyles.buttonPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
