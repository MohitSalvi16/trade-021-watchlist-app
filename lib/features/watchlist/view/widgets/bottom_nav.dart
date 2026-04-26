import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Static bottom navigation matching the demo. The other tabs are non-interactive
/// for this exercise — only Watchlist is implemented.
class WatchlistBottomNav extends StatelessWidget {
  const WatchlistBottomNav({super.key});

  static const _items = <_NavItem>[
    _NavItem(label: 'Watchlist', icon: Icons.bookmark_outline, selected: true),
    _NavItem(label: 'Orders', icon: Icons.shopping_cart_outlined),
    _NavItem(label: 'GTT+', icon: Icons.flash_on_outlined),
    _NavItem(label: 'Portfolio', icon: Icons.work_outline),
    _NavItem(label: 'Funds', icon: Icons.account_balance_wallet_outlined),
    _NavItem(label: 'Profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.7)),
      ),
      padding: EdgeInsets.fromLTRB(
        4,
        8,
        4,
        4 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Row(
        children: [
          for (final item in _items)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    size: 22,
                    color: item.selected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: AppTextStyles.navLabel.copyWith(
                      color: item.selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: item.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
}
