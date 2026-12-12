import 'transaction.dart';

/// Ringkasan keuangan dalam satu bulan.
class MonthSummary {
  const MonthSummary({required this.totalIncome, required this.totalExpense});

  final int totalIncome;
  final int totalExpense;

  int get balance => totalIncome - totalExpense;
}

/// Total pengeluaran per kategori untuk layar Statistik.
class CategoryTotal {
  const CategoryTotal({required this.category, required this.total, required this.percent});

  final Category category;
  final int total;
  final double percent; // 0.0 sampai 1.0
}

/// Kelompok transaksi pada satu tanggal (untuk header tanggal di daftar).
class DateGroup {
  const DateGroup({required this.date, required this.items, required this.dayTotal});

  final DateTime date;
  final List<Transaction> items;
  final int dayTotal; // pemasukan - pengeluaran hari itu
}
