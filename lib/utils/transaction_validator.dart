import '../models/transaction.dart';
import 'app_strings.dart';

/// Aturan validasi form transaksi.
/// Setiap fungsi mengembalikan pesan error, atau null bila input sudah benar.
abstract final class TransactionValidator {
  static const maxAmount = 999999999999;
  static const maxNoteLength = 100;

  static String? validateAmount(String input) {
    final value = int.tryParse(input);
    if (value == null || value <= 0) return AppStrings.validationAmountRequired;
    if (value > maxAmount) return AppStrings.validationAmountMax;
    return null;
  }

  static String? validateCategory(Category? category, TransactionType type) {
    if (category == null || category.type != type) return AppStrings.validationCategoryRequired;
    return null;
  }

  static String? validateDate(DateTime date, DateTime today) {
    if (date.isAfter(today)) return AppStrings.validationDateFuture;
    return null;
  }

  static String? validateNote(String note) {
    if (note.length > maxNoteLength) return AppStrings.validationNoteMax;
    return null;
  }
}
