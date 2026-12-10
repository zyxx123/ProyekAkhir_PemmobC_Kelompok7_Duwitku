import 'package:intl/intl.dart';

import '../models/year_month.dart';

/// Format nominal ke teks Rupiah.
abstract final class CurrencyFormatter {
  /// 1250000 -> "Rp 1.250.000"
  static String formatRp(int amount) {
    final text = NumberFormat.decimalPattern('id_ID').format(amount.abs());
    return '${amount < 0 ? '-' : ''}Rp $text';
  }

  /// Pemasukan 50000 -> "+ Rp 50.000", pengeluaran 20000 -> "- Rp 20.000"
  static String formatRpWithSign(int amount, {required bool isIncome}) {
    final text = formatRp(amount.abs());
    if (amount == 0) return text;
    return isIncome ? '+ $text' : '- $text';
  }
}

/// Format tanggal ke Bahasa Indonesia.
/// `initializeDateFormatting('id_ID')` dipanggil sekali di main().
abstract final class DateFormatter {
  /// "Senin, 12 Oktober 2026"
  static String formatFull(DateTime date) => DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);

  /// "12 Okt 2026"
  static String formatMedium(DateTime date) => DateFormat('d MMM yyyy', 'id_ID').format(date);

  /// "Oktober 2026"
  static String formatMonthYear(YearMonth month) =>
      DateFormat('MMMM yyyy', 'id_ID').format(DateTime(month.year, month.month));
}

/// Membuang jam/menit/detik, hanya menyisakan tanggal.
DateTime dateOnly(DateTime dateTime) => DateTime(dateTime.year, dateTime.month, dateTime.day);
