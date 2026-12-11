import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/summaries.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../viewmodels/transaction_list_view_model.dart';
import 'widgets/bubble_widgets.dart';
import 'widgets/state_views.dart';
import 'widgets/transaction_widgets.dart';

/// Layar Transaksi: pencarian, filter jenis, dan daftar per tanggal.
class TransactionListScreen extends StatelessWidget {
  const TransactionListScreen({super.key, required this.onTransactionTap});

  final ValueChanged<int> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TransactionListViewModel(context.read<TransactionRepository>()),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final viewModel = context.watch<TransactionListViewModel>();
    final colors = ExtendedColors.of(context);
    final pill = BorderRadius.circular(AppShapes.minTouchTarget);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: AppStrings.titleTransactions),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              child: TextField(
                onChanged: viewModel.search,
                decoration: InputDecoration(
                  hintText: AppStrings.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  enabledBorder: OutlineInputBorder(borderRadius: pill, borderSide: BorderSide(color: colors.bubbleBorder)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: pill,
                    borderSide: BorderSide(color: AppColors.lime.withValues(alpha: 0.6), width: 2),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(Spacing.md, 14, Spacing.md, Spacing.sm),
              child: Row(
                children: [
                  for (final (type, label) in const [
                    (null, AppStrings.filterAll),
                    (TransactionType.expense, AppStrings.typeExpense),
                    (TransactionType.income, AppStrings.typeIncome),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: Spacing.sm),
                      child: PillChip(
                        label: label,
                        selected: viewModel.selectedType == type,
                        onTap: () => viewModel.selectType(type),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _buildList(viewModel)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(TransactionListViewModel viewModel) {
    final groups = viewModel.groups;
    if (groups.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(Spacing.md),
        children: [
          EmptyView(
            message: viewModel.hasAnyTransaction ? AppStrings.emptyNoFilterResults : AppStrings.emptyNoTransactions,
          ),
        ],
      );
    }

    // Gabungkan header tanggal dan transaksinya menjadi satu daftar baris
    final rows = <Object>[for (final group in groups) ...[group, ...group.items]];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, AppShapes.navClearance),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is DateGroup) return _DateHeader(key: ValueKey('h_${row.date}'), group: row);
        final transaction = row as Transaction;
        return Padding(
          key: ValueKey('t_${transaction.id}'),
          padding: const EdgeInsets.only(bottom: 10),
          child: TransactionItem(transaction: transaction, onTap: () => onTransactionTap(transaction.id)),
        );
      },
    );
  }
}

/// Judul tanggal + total bersih hari itu.
class _DateHeader extends StatelessWidget {
  const _DateHeader({super.key, required this.group});

  final DateGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ExtendedColors.of(context);
    final isPositive = group.dayTotal >= 0;
    final style = theme.textTheme.labelMedium;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.xs, Spacing.sm, Spacing.xs, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(DateFormatter.formatFull(group.date), style: style?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(
            CurrencyFormatter.formatRpWithSign(group.dayTotal, isIncome: isPositive),
            style: style?.copyWith(color: isPositive ? colors.income : colors.expense),
          ),
        ],
      ),
    );
  }
}
