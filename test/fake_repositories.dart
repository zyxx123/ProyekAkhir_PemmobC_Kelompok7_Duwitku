import 'package:duwitku/models/exchange_rate.dart';
import 'package:duwitku/models/transaction.dart';
import 'package:duwitku/repositories/rate_repository.dart';
import 'package:duwitku/repositories/transaction_repository.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier, Listenable;

/// Repository palsu (disimpan di memori) agar ViewModel bisa dites tanpa database.
class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository([List<Transaction> initial = const []]) : _items = [...initial];

  final List<Transaction> _items;
  final _notifier = _Notifier();
  bool shouldFail = false;
  Transaction? lastSaved;

  @override
  Listenable get changes => _notifier;

  @override
  List<Transaction> getAll() => [..._items]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Transaction? getById(int id) {
    for (final t in _items) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  Future<void> save(Transaction transaction) async {
    if (shouldFail) throw Exception('gagal');
    lastSaved = transaction;
    _items.removeWhere((t) => t.id == transaction.id);
    _items.add(transaction);
    _notifier.notify();
  }

  @override
  Future<void> delete(int id) async {
    if (shouldFail) throw Exception('gagal');
    _items.removeWhere((t) => t.id == id);
    _notifier.notify();
  }
}

/// ChangeNotifier kecil agar bisa memanggil notifyListeners() dari luar.
class _Notifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class FakeRateRepository implements RateRepository {
  RatesResult? result; // null = lempar error
  int callCount = 0;

  @override
  Future<RatesResult> getRates() async {
    callCount++;
    final value = result;
    if (value == null) throw const RateException('Tidak ada internet');
    return value;
  }
}

/// Membuat transaksi contoh dengan nilai bawaan.
Transaction makeTransaction({
  int id = 1,
  TransactionType type = TransactionType.expense,
  int amount = 10000,
  Category category = Category.food,
  DateTime? date,
  String note = '',
}) =>
    Transaction(
      id: id,
      type: type,
      amount: amount,
      category: category,
      date: date ?? DateTime(2026, 10, 5),
      note: note,
    );
