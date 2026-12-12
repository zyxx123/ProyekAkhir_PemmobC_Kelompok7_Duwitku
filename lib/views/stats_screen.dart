import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/transaction_repository.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../viewmodels/stats_view_model.dart';
import 'widgets/bubble_widgets.dart';
import 'widgets/state_views.dart';
import 'widgets/stats_widgets.dart';

/// Layar Statistik: pengeluaran per kategori dalam satu bulan.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => StatsViewModel(context.read<TransactionRepository>()),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final viewModel = context.watch<StatsViewModel>();
    final theme = Theme.of(context);
    final items = viewModel.categoryTotals;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: AppStrings.titleStats),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, AppShapes.navClearance),
                children: [
                  MonthSelector(
                    month: viewModel.selectedMonth,
                    canGoNext: viewModel.canGoNext,
                    onPrevious: viewModel.previousMonth,
                    onNext: viewModel.nextMonth,
                  ),
                  const SizedBox(height: Spacing.md),
                  if (items.isEmpty)
                    const EmptyView(message: AppStrings.emptyNoExpensesThisMonth)
                  else ...[
                    BubbleCard(
                      radius: AppShapes.smallCard,
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.statsTotalExpense,
                                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                                const SizedBox(height: Spacing.xs),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    CurrencyFormatter.formatRp(viewModel.totalExpense),
                                    style: theme.textTheme.headlineSmall?.copyWith(color: ExtendedColors.of(context).expense),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconBadge(icon: Icons.pie_chart_rounded, color: theme.colorScheme.primary),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Spacing.xs, Spacing.lg, Spacing.xs, Spacing.sm + Spacing.xs),
                      child: Text(AppStrings.expenseByCategory, style: theme.textTheme.titleMedium),
                    ),
                    for (final item in items)
                      Padding(
                        key: ValueKey(item.category),
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CategoryTotalItem(category: item.category, total: item.total, percent: item.percent),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
