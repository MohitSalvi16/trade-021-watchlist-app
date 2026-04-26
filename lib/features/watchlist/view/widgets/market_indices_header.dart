import 'package:flutter/material.dart';

import '../../../../core/extensions/num_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/market_index.dart';

class MarketIndicesHeader extends StatelessWidget {
  const MarketIndicesHeader({super.key, required this.indices});

  final List<MarketIndex> indices;

  @override
  Widget build(BuildContext context) {
    if (indices.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: _IndexCard(index: indices[0])),
          Container(
            width: 1,
            height: 56,
            color: AppColors.divider,
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          if (indices.length > 1) Expanded(child: _IndexCard(index: indices[1])),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.iconDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _IndexCard extends StatelessWidget {
  const _IndexCard({required this.index});

  final MarketIndex index;

  @override
  Widget build(BuildContext context) {
    final changeColor = index.isPositive
        ? AppColors.positive
        : AppColors.negative;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                index.name,
                style: AppTextStyles.indexName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              index.exchange.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(index.value.toIndianFormatted(), style: AppTextStyles.indexValue),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${index.isPositive ? '' : ''}${index.change.toIndianFormatted()} (${index.changePercent.toStringAsFixed(2)}%)',
                style: AppTextStyles.indexChange.copyWith(color: changeColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
