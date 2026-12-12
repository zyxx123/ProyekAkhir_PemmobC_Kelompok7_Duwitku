import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/summaries.dart';
import '../models/transaction.dart';
import '../models/year_month.dart';
import '../repositories/transaction_repository.dart';
import '../utils/transaction_calculator.dart';

/// ViewModel Statistik: pengeluaran per kategori pada bulan yang dipilih.
class StatsViewModel extends ChangeNotifier {
  StatsViewModel(this._repository, {DateTime Function()? now}) : _now = now ?? DateTime.now {
    selectedMonth = YearMonth.from(_now());
    _repository.changes.addListener(_load);
    _load();
  }

  final TransactionRepository _repository;
  final DateTime Function() _now;
  List<Transaction> _transactions = [];

  late YearMonth selectedMonth;

  // ---------- Data untuk View ----------
  List<CategoryTotal> get categoryTotals => TransactionCalculator.expenseByCategory(_transactions, selectedMonth);
  int get totalExpense => categoryTotals.fold(0, (sum, item) => sum + item.total);
  bool get canGoNext => selectedMonth < YearMonth.from(_now()); // tidak bisa melewati bulan ini

  // ---------- Aksi dari View ----------
  void previousMonth() {
    selectedMonth = selectedMonth.minusMonths(1);
    notifyListeners();
  }

  void nextMonth() {
    if (!canGoNext) return;
    selectedMonth = selectedMonth.plusMonths(1);
    notifyListeners();
  }

  void _load() {
    _transactions = _repository.getAll();
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.changes.removeListener(_load);
    super.dispose();
  }
}
