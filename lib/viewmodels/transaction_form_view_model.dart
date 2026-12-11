import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../utils/formatters.dart';
import '../utils/transaction_validator.dart';

/// ViewModel Form tambah/edit transaksi.
/// [transactionId] kosong = tambah baru, terisi = edit transaksi lama.
class TransactionFormViewModel extends ChangeNotifier {
  TransactionFormViewModel(
    this._repository, {
    this.transactionId,
    TransactionType initialType = TransactionType.expense,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        type = initialType {
    date = today;
    final id = transactionId;
    if (id != null) _loadOldData(id);
  }

  final TransactionRepository _repository;
  final DateTime Function() _now;
  final int? transactionId;

  // ---------- Isi form ----------
  TransactionType type;
  String amountInput = ''; // angka saja, mis. "25000"
  Category? category;
  late DateTime date;
  String note = '';

  // ---------- Pesan error (null = tidak ada error) ----------
  String? amountError;
  String? categoryError;
  String? dateError;
  String? noteError;

  bool isSaving = false;
  bool notFound = false; // transaksi yang mau diedit tidak ada

  bool get isEditMode => transactionId != null;
  DateTime get today => dateOnly(_now());

  void _loadOldData(int id) {
    final old = _repository.getById(id);
    if (old == null) {
      notFound = true;
      return;
    }
    type = old.type;
    amountInput = old.amount.toString();
    category = old.category;
    date = old.date;
    note = old.note;
  }

  // ---------- Aksi dari View ----------
  void changeType(TransactionType newType) {
    type = newType;
    // Kategori lama dibuang bila tidak cocok dengan jenis baru
    if (category?.type != newType) category = null;
    categoryError = null;
    notifyListeners();
  }

  void changeAmount(String digits) {
    amountInput = digits;
    amountError = null;
    notifyListeners();
  }

  void changeCategory(Category newCategory) {
    category = newCategory;
    categoryError = null;
    notifyListeners();
  }

  void changeDate(DateTime newDate) {
    date = dateOnly(newDate);
    dateError = null;
    notifyListeners();
  }

  void changeNote(String newNote) {
    note = newNote;
    noteError = null;
    notifyListeners();
  }

  /// Validasi lalu simpan. Mengembalikan true bila berhasil (View lalu menutup layar).
  Future<bool> save() async {
    amountError = TransactionValidator.validateAmount(amountInput);
    categoryError = TransactionValidator.validateCategory(category, type);
    dateError = TransactionValidator.validateDate(date, today);
    noteError = TransactionValidator.validateNote(note);
    final selectedCategory = category;
    final isValid = amountError == null && categoryError == null && dateError == null && noteError == null;
    if (!isValid || selectedCategory == null) {
      notifyListeners();
      return false;
    }

    isSaving = true;
    notifyListeners();
    try {
      await _repository.save(Transaction(
        id: transactionId ?? 0,
        type: type,
        amount: int.parse(amountInput),
        category: selectedCategory,
        date: date,
        note: note.trim(),
      ));
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
