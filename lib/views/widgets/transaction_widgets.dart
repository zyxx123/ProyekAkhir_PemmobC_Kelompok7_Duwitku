import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../models/transaction.dart';
import '../../utils/app_theme.dart';
import 'bubble_widgets.dart';
import 'category_ui.dart';

/// Satu baris transaksi bergaya "bubble item": ikon kategori, nama, catatan · tanggal, nominal +/−.
class TransactionItem extends StatelessWidget {
  const TransactionItem({super.key, required this.transaction, required this.onTap});

  final Transaction transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ExtendedColors.of(context);
    final isIncome = transaction.isIncome;
    final note = transaction.note.trim();
    final date = DateFormatter.formatMedium(transaction.date);
    return BubbleItem(
      onTap: onTap,
      child: Row(
        children: [
          CategoryIcon(category: transaction.category),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.category.label, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  note.isEmpty ? date : '$note · $date',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: Spacing.sm),
          Text(
            CurrencyFormatter.formatRpWithSign(transaction.amount, isIncome: isIncome),
            style: theme.textTheme.titleSmall?.copyWith(
              color: isIncome ? colors.income : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu kecil ringkasan arus kas (Pemasukan / Pengeluaran) dengan kotak ikon panah.
class CashflowCard extends StatelessWidget {
  const CashflowCard({super.key, required this.label, required this.amount, required this.isIncome, this.coloredAmount = false});

  final String label;
  final int amount;
  final bool isIncome;
  final bool coloredAmount; // true = nominal diwarnai hijau/merah

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ExtendedColors.of(context);
    final color = isIncome ? colors.income : colors.expense;
    return BubbleCard(
      radius: AppShapes.smallCard,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
                color: color,
                size: 32,
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatRp(amount),
              style: theme.textTheme.titleMedium?.copyWith(
                color: coloredAmount ? color : theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
