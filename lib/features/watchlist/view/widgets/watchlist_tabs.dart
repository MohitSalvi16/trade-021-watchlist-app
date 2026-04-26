import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/watchlist.dart';

class WatchlistTabs extends StatelessWidget {
  const WatchlistTabs({
    super.key,
    required this.watchlists,
    required this.activeId,
    required this.onSelected,
  });

  final List<Watchlist> watchlists;
  final String? activeId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: watchlists.length,
        separatorBuilder: (_, __) => const SizedBox(width: 28),
        itemBuilder: (_, i) {
          final w = watchlists[i];
          final selected = w.id == activeId;
          return _TabItem(
            label: w.name,
            selected: selected,
            onTap: () => onSelected(w.id),
          );
        },
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 48,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Text(
              label,
              style: selected
                  ? AppTextStyles.tabSelected
                  : AppTextStyles.tabUnselected,
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2.5,
              width: selected ? 36 : 0,
              decoration: const BoxDecoration(
                color: AppColors.tabIndicator,
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
