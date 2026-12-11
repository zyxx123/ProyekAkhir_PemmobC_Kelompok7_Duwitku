import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/transaction_repository.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../viewmodels/transaction_detail_view_model.dart';
import 'widgets/bubble_widgets.dart';
import 'widgets/category_ui.dart';
import 'widgets/state_views.dart';

/// Layar Detail transaksi dengan tombol Edit dan Hapus.
class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.transactionId, required this.onEditClick});

  final int transactionId;
  final ValueChanged<int> onEditClick;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TransactionDetailViewModel(context.read<TransactionRepository>(), transactionId),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final viewModel = context.watch<TransactionDetailViewModel>();
    final transaction = viewModel.transaction;

    Future<void> onDeletePressed() async {
      if (!await showConfirmDeleteDialog(context)) return;
      final success = await viewModel.delete();
      if (!context.mounted) return;
      final message = success ? AppStrings.successDeleted : AppStrings.msgDeleteFailed;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      if (success) Navigator.pop(context);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: AppStrings.titleTransactionDetail, onBack: () => Navigator.pop(context)),
            Expanded(
              child: transaction == null
                  ? ErrorView(message: AppStrings.msgTransactionNotFound, onRetry: () => Navigator.pop(context))
                  : _buildDetail(context, viewModel, onDeletePressed),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(BuildContext context, TransactionDetailViewModel viewModel, VoidCallback onDeletePressed) {
    final transaction = viewModel.transaction!;
    final theme = Theme.of(context);
    final colors = ExtendedColors.of(context);
    final note = transaction.note.trim();
    final errorColor = theme.colorScheme.error;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, Spacing.sm, 20, Spacing.lg),
      children: [
        BubbleCard(
          child: Column(
            children: [
              CategoryIcon(category: transaction.category, size: 64),
              const SizedBox(height: Spacing.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CurrencyFormatter.formatRpWithSign(transaction.amount, isIncome: transaction.isIncome),
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: transaction.isIncome ? colors.income : colors.expense,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: ShapeDecoration(color: theme.colorScheme.primaryContainer, shape: const StadiumBorder()),
                child: Text(
                  '${transaction.category.label} · ${transaction.type.label}',
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        BubbleCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel(AppStrings.formDateCardLabel),
              Text(DateFormatter.formatFull(transaction.date), style: theme.textTheme.titleSmall),
              const SizedBox(height: Spacing.md),
              const FieldLabel(AppStrings.formNoteLabel),
              Text(
                note.isEmpty ? AppStrings.detailNoNote : note,
                style: note.isEmpty
                    ? theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      )
                    : theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Row(
          children: [
            Expanded(
              child: Material(
                color: errorColor.withValues(alpha: 0.1),
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: viewModel.isDeleting ? null : onDeletePressed,
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: errorColor),
                        const SizedBox(width: Spacing.sm),
                        Text(AppStrings.detailDelete, style: TextStyle(color: errorColor, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: Spacing.sm + Spacing.xs),
            Expanded(
              flex: 2,
              child: LimeButton(
                label: AppStrings.detailEdit,
                icon: Icons.edit_rounded,
                onPressed: viewModel.isDeleting ? null : () => onEditClick(transactionId),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
