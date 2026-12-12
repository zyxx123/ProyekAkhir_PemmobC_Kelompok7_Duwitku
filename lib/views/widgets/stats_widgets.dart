import 'package:flutter/material.dart';

import '../../utils/app_strings.dart';
import '../../utils/formatters.dart';
import '../../models/transaction.dart';
import '../../models/year_month.dart';
import '../../utils/app_theme.dart';
import 'bubble_widgets.dart';
import 'category_ui.dart';

/// Pemilih bulan berbentuk pil: panah kiri/kanan + teks "Oktober 2026".
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  final YearMonth month;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return BubbleItem(
      radius: AppShapes.minTouchTarget,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: AppStrings.previousMonth,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Text(DateFormatter.formatMonthYear(month), style: Theme.of(context).textTheme.titleSmall),
          IconButton(
            onPressed: canGoNext ? onNext : null,
            tooltip: AppStrings.nextMonth,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// Satu baris pengeluaran per kategori dengan progress bar lime yang menyala.
class CategoryTotalItem extends StatelessWidget {
  const CategoryTotalItem({super.key, required this.category, required this.total, required this.percent});

  final Category category;
  final int total;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BubbleItem(
      child: Row(
        children: [
          CategoryIcon(category: category),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category.label, style: theme.textTheme.titleSmall),
                    Text(
                      CurrencyFormatter.formatRp(total),
                      style: theme.textTheme.titleSmall?.copyWith(color: ExtendedColors.of(context).expense),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.sm),
                Row(
                  children: [
                    Expanded(child: _GlowProgressBar(value: percent)),
                    const SizedBox(width: Spacing.sm),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${(percent * 100).round()}%',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowProgressBar extends StatelessWidget {
  const _GlowProgressBar({required this.value});

  final double value; // 0.0 sampai 1.0

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppShapes.progressHeight,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppShapes.progressHeight),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.lime, AppColors.limeLight]),
            borderRadius: BorderRadius.circular(AppShapes.progressHeight),
            boxShadow: [BoxShadow(color: AppColors.lime.withValues(alpha: 0.55), blurRadius: 12)],
          ),
        ),
      ),
    );
  }
}
