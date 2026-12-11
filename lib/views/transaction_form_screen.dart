import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/transaction_validator.dart';
import '../viewmodels/transaction_form_view_model.dart';
import 'widgets/bubble_widgets.dart';
import 'widgets/form_widgets.dart';
import 'widgets/state_views.dart';

/// Layar Form tambah / edit transaksi.
class TransactionFormScreen extends StatelessWidget {
  const TransactionFormScreen({super.key, this.transactionId, this.initialType = TransactionType.expense});

  final int? transactionId; // diisi saat edit
  final TransactionType initialType;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TransactionFormViewModel(
        context.read<TransactionRepository>(),
        transactionId: transactionId,
        initialType: initialType,
      ),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final viewModel = context.watch<TransactionFormViewModel>();

    Future<void> onSavePressed() async {
      final success = await viewModel.save();
      if (!context.mounted) return;
      if (success) Navigator.pop(context); // kembali setelah tersimpan
    }

    if (viewModel.notFound) {
      return Scaffold(
        body: SafeArea(
          child: ErrorView(message: AppStrings.msgTransactionNotFound, onRetry: () => Navigator.pop(context)),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              onBack: () => Navigator.pop(context),
              trailing: TypeToggle(selected: viewModel.type, onSelected: viewModel.changeType),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, Spacing.sm, 20, Spacing.md),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: Spacing.xs, bottom: Spacing.md),
                    child: Text(
                      viewModel.isEditMode ? AppStrings.titleEditTransaction : AppStrings.titleAddTransaction,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  BubbleCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(AppStrings.formAmountCardLabel),
                        AmountTextField(
                          value: viewModel.amountInput,
                          onChanged: viewModel.changeAmount,
                          errorText: viewModel.amountError,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  BubbleCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CategoryPicker(
                          categories: Category.ofType(viewModel.type),
                          selected: viewModel.category,
                          onSelected: viewModel.changeCategory,
                          errorText: viewModel.categoryError,
                        ),
                        const SizedBox(height: Spacing.md),
                        DatePickerField(
                          date: viewModel.date,
                          lastDate: viewModel.today,
                          onDateSelected: viewModel.changeDate,
                          errorText: viewModel.dateError,
                        ),
                        const SizedBox(height: Spacing.md),
                        const FieldLabel(AppStrings.formNoteCardLabel),
                        TextFormField(
                          initialValue: viewModel.note,
                          onChanged: viewModel.changeNote,
                          maxLength: TransactionValidator.maxNoteLength,
                          maxLines: 3,
                          minLines: 1,
                          style: Theme.of(context).textTheme.titleSmall,
                          decoration: InputDecoration(
                            hintText: AppStrings.formNotePlaceholder,
                            errorText: viewModel.noteError,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.md),
              child: LimeButton(
                label: AppStrings.formSave,
                isLoading: viewModel.isSaving,
                onPressed: viewModel.isSaving ? null : onSavePressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
