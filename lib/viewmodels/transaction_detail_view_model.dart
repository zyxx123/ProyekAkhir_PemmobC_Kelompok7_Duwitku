import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

/// ViewModel Detail transaksi: menampilkan satu transaksi dan menghapusnya.
class TransactionDetailViewModel extends ChangeNotifier {
  TransactionDetailViewModel(this._repository, this.transactionId) {
    _repository.changes.addListener(_load); // ikut berubah setelah transaksi diedit
    _load();
  }

  final TransactionRepository _repository;
  final int transactionId;

  Transaction? transaction; // null = tidak ditemukan
  bool isDeleting = false;

  void _load() {
    // Selama proses hapus, data lama tetap ditampilkan sampai layar ditutup
    if (isDeleting) return;
    transaction = _repository.getById(transactionId);
    notifyListeners();
  }

  /// Hapus transaksi. Mengembalikan true bila berhasil (View lalu menutup layar).
  Future<bool> delete() async {
    isDeleting = true;
    notifyListeners();
    try {
      await _repository.delete(transactionId);
      return true;
    } catch (_) {
      isDeleting = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _repository.changes.removeListener(_load);
    super.dispose();
  }
}
