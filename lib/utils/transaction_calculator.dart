import '../models/summaries.dart';
import '../models/transaction.dart';
import '../models/year_month.dart';

/// Kumpulan perhitungan dari daftar transaksi (dipakai oleh ViewModel).
abstract final class TransactionCalculator {
  /// Saldo = semua pemasukan - semua pengeluaran.
  static int totalBalance(List<Transaction> transactions) {
    var balance = 0;
    for (final t in transactions) {
      balance += t.isIncome ? t.amount : -t.amount;
    }
    return balance;
  }

  /// Total pemasukan & pengeluaran pada satu bulan.
  static MonthSummary monthSummary(List<Transaction> transactions, YearMonth month) {
    var income = 0;
    var expense = 0;
    for (final t in transactions) {
      if (!month.contains(t.date)) continue;
      if (t.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return MonthSummary(totalIncome: income, totalExpense: expense);
  }

  /// Saring berdasarkan jenis (null = semua) dan kata kunci catatan.
  static List<Transaction> filter(List<Transaction> transactions, TransactionType? type, String query) {
    final keyword = query.trim().toLowerCase();
    return transactions.where((t) {
      final matchType = type == null || t.type == type;
      final matchNote = keyword.isEmpty || t.note.toLowerCase().contains(keyword);
      return matchType && matchNote;
    }).toList();
  }

  /// Total pengeluaran per kategori pada satu bulan, urut dari yang terbesar.
  static List<CategoryTotal> expenseByCategory(List<Transaction> transactions, YearMonth month) {
    final totals = <Category, int>{};
    var totalExpense = 0;
    for (final t in transactions) {
      if (t.isIncome || !month.contains(t.date)) continue;
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
      totalExpense += t.amount;
    }
    if (totalExpense == 0) return [];

    final result = [
      for (final entry in totals.entries)
        CategoryTotal(category: entry.key, total: entry.value, percent: entry.value / totalExpense),
    ];
    result.sort((a, b) => b.total.compareTo(a.total));
    return result;
  }

  /// Kelompokkan per tanggal (terbaru di atas) beserta total bersih per hari.
  static List<DateGroup> groupByDate(List<Transaction> transactions) {
    final grouped = <DateTime, List<Transaction>>{};
    for (final t in transactions) {
      grouped.putIfAbsent(t.date, () => []).add(t);
    }
    final groups = [
      for (final entry in grouped.entries)
        DateGroup(date: entry.key, items: entry.value, dayTotal: totalBalance(entry.value)),
    ];
    groups.sort((a, b) => b.date.compareTo(a.date));
    return groups;
  }
}
