import 'package:flutter/material.dart';

import '../../../../core/extensions/num_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/stock.dart';

class StockTile extends StatelessWidget {
  const StockTile({super.key, required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    final priceColor = stock.isPositive
        ? AppColors.positive
        : AppColors.negative;

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.7),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stock.symbol,
                  style: AppTextStyles.stockSymbol,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(stock.subtitle, style: AppTextStyles.stockSubtitle),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                stock.lastPrice.toIndianFormatted(),
                style: AppTextStyles.stockPrice.copyWith(color: priceColor),
              ),
              const SizedBox(height: 4),
              Text(
                _changeLabel(stock),
                style: AppTextStyles.stockChange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _changeLabel(Stock s) {
    if (s.change == 0 && s.changePercent == 0) {
      return '0.00 0.00%';
    }
    final change = s.change.toIndianFormatted();
    final pct = s.changePercent.toStringAsFixed(2);
    return '$change (${s.changePercent >= 0 ? '' : ''}$pct%)';
  }
}
