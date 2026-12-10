import 'package:flutter/material.dart';

import '../../utils/app_strings.dart';
import '../../models/transaction.dart';
import '../../utils/app_theme.dart';
import 'bubble_widgets.dart';

/// Label & ikon tampilan untuk setiap kategori (urusan UI, bukan domain).
extension CategoryUi on Category {
  String get label => switch (this) {
        Category.food => AppStrings.categoryFood,
        Category.transport => AppStrings.categoryTransport,
        Category.shopping => AppStrings.categoryShopping,
        Category.bills => AppStrings.categoryBills,
        Category.entertainment => AppStrings.categoryEntertainment,
        Category.health => AppStrings.categoryHealth,
        Category.education => AppStrings.categoryEducation,
        Category.otherExpense => AppStrings.categoryOtherExpense,
        Category.allowance => AppStrings.categoryAllowance,
        Category.salary => AppStrings.categorySalary,
        Category.bonus => AppStrings.categoryBonus,
        Category.otherIncome => AppStrings.categoryOtherIncome,
      };

  IconData get icon => switch (this) {
        Category.food => Icons.restaurant_rounded,
        Category.transport => Icons.directions_car_rounded,
        Category.shopping => Icons.shopping_cart_rounded,
        Category.bills => Icons.receipt_rounded,
        Category.entertainment => Icons.movie_rounded,
        Category.health => Icons.medical_services_rounded,
        Category.education => Icons.school_rounded,
        Category.otherExpense => Icons.more_horiz_rounded,
        Category.allowance => Icons.account_balance_wallet_rounded,
        Category.salary => Icons.attach_money_rounded,
        Category.bonus => Icons.card_giftcard_rounded,
        Category.otherIncome => Icons.more_horiz_rounded,
      };
}

extension TransactionTypeUi on TransactionType {
  String get label => switch (this) {
        TransactionType.income => AppStrings.typeIncome,
        TransactionType.expense => AppStrings.typeExpense,
      };
}

/// Ikon kategori dalam kotak membulat: hijau untuk pemasukan, merah untuk pengeluaran.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = AppShapes.iconCircle});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = ExtendedColors.of(context);
    final color = category.type == TransactionType.income ? colors.income : colors.expense;
    return IconBadge(icon: category.icon, color: color, size: size);
  }
}
