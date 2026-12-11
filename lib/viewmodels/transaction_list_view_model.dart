import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/summaries.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../utils/transaction_calculator.dart';

/// ViewModel layar Transaksi: daftar per tanggal dengan filter jenis & pencarian.
class TransactionListViewModel extends ChangeNotifier {
  TransactionListViewModel(this._repository) {
    _repository.changes.addListener(_load);
    _load();
  }

  final TransactionRepository _repository;
  List<Transaction> _transactions = [];
  TransactionType? _selectedType; // null = Semua
  String _query = '';

  // ---------- Data untuk View ----------
  TransactionType? get selectedType => _selectedType;
  bool get hasAnyTransaction => _transactions.isNotEmpty;
  List<DateGroup> get groups =>
      TransactionCalculator.groupByDate(TransactionCalculator.filter(_transactions, _selectedType, _query));
  
  // ---------- Aksi dari View ----------
  void selectType(TransactionType? type) {
    _selectedType = type;
    notifyListeners();
  }

  void search(String query) {
    _query = query;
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
