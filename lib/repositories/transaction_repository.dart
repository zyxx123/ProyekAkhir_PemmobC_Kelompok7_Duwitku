import 'package:flutter/foundation.dart' show Listenable;
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction.dart';

/// Tempat menyimpan dan membaca transaksi dari database lokal Hive.
///
/// Setiap transaksi disimpan sebagai Map dengan key = id transaksi.
class TransactionRepository {
  TransactionRepository(this._box);

  static const boxName = 'transactions';

  final Box<Map> _box;

  /// Berubah setiap kali isi database berubah. ViewModel mendengarkan ini
  /// supaya tampilan otomatis ikut ter-update.
  Listenable get changes => _box.listenable();

  /// Semua transaksi, urut dari tanggal terbaru.
  List<Transaction> getAll() {
    final maps = _box.values.toList();
    // Urut tanggal terbaru; bila tanggal sama, yang terakhir dibuat di atas
    maps.sort((a, b) {
      final byDate = (b['date'] as String).compareTo(a['date'] as String);
      return byDate != 0 ? byDate : (b['createdAt'] as int).compareTo(a['createdAt'] as int);
    });
    return maps.map(_fromMap).whereType<Transaction>().toList();
  }

  Transaction? getById(int id) {
    final map = _box.get(id);
    return map == null ? null : _fromMap(map);
  }

  /// Menyimpan transaksi baru (id = 0) atau memperbarui transaksi lama.
  Future<void> save(Transaction transaction) async {
    final isNew = transaction.id == 0;
    final id = isNew ? _nextId() : transaction.id;
    // Saat edit, waktu pembuatan aslinya dipertahankan
    final createdAt = _box.get(id)?['createdAt'] ?? DateTime.now().millisecondsSinceEpoch;
    await _box.put(id, {
      'id': id,
      'type': transaction.type.name,
      'amount': transaction.amount,
      'category': transaction.category.name,
      'date': transaction.date.toIso8601String().substring(0, 10), // "2026-12-09"
      'note': transaction.note,
      'createdAt': createdAt,
    });
  }

  Future<void> delete(int id) => _box.delete(id);

  int _nextId() {
    final ids = _box.keys.whereType<int>();
    return ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b) + 1;
  }

  /// Mengubah Map dari database menjadi objek Transaction (null bila datanya rusak).
  Transaction? _fromMap(Map map) {
    final type = TransactionType.values.asNameMap()[map['type']];
    final category = Category.values.asNameMap()[map['category']];
    if (type == null || category == null) return null;
    return Transaction(
      id: map['id'] as int,
      type: type,
      amount: map['amount'] as int,
      category: category,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String? ?? '',
    );
  }
}
