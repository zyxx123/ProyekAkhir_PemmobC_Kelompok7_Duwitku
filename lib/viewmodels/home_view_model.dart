import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/transaction.dart';
import '../models/year_month.dart';
import '../repositories/transaction_repository.dart';
import '../utils/transaction_calculator.dart';

/// ViewModel layar Beranda: saldo, ringkasan bulan ini, dan 5 transaksi terbaru.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository, {DateTime Function()? now}) : _now = now ?? DateTime.now {
    _repository.changes.addListener(_load); // muat ulang setiap database berubah
    _load();
  }

  final TransactionRepository _repository;
  final DateTime Function() _now; // bisa diganti di unit test
  List<Transaction> _transactions = [];

  // ---------- Data untuk View ----------
  YearMonth get month => YearMonth.from(_now());
  int get balance => TransactionCalculator.totalBalance(_transactions);
  int get monthIncome => TransactionCalculator.monthSummary(_transactions, month).totalIncome;
  int get monthExpense => TransactionCalculator.monthSummary(_transactions, month).totalExpense;
  List<Transaction> get recentTransactions => _transactions.take(5).toList();

  void _load() {
    _transactions = _repository.getAll();
    notifyListeners(); // beri tahu View agar menggambar ulang
  }

  @override
  void dispose() {
    _repository.changes.removeListener(_load);
    super.dispose();
  }
}
