/// Jenis transaksi.
enum TransactionType { income, expense }

/// Kategori transaksi beserta jenisnya.
/// Label & ikon tampilan ada di layer UI (`category_ui.dart`), bukan di sini.
enum Category {
  // Pengeluaran
  food(TransactionType.expense),
  transport(TransactionType.expense),
  shopping(TransactionType.expense),
  bills(TransactionType.expense),
  entertainment(TransactionType.expense),
  health(TransactionType.expense),
  education(TransactionType.expense),
  otherExpense(TransactionType.expense),
  // Pemasukan
  allowance(TransactionType.income),
  salary(TransactionType.income),
  bonus(TransactionType.income),
  otherIncome(TransactionType.income);

  const Category(this.type);

  final TransactionType type;

  static List<Category> ofType(TransactionType type) =>
      values.where((category) => category.type == type).toList();
}

/// Satu catatan transaksi keuangan (model domain, independen dari database).
class Transaction {
  const Transaction({
    this.id = 0,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
  });

  final int id; // 0 = belum tersimpan
  final TransactionType type;
  final int amount; // Rupiah, > 0
  final Category category;
  final DateTime date; // hanya tanggal (tanpa jam)
  final String note;

  bool get isIncome => type == TransactionType.income;

  @override
  bool operator ==(Object other) =>
      other is Transaction &&
      other.id == id &&
      other.type == type &&
      other.amount == amount &&
      other.category == category &&
      other.date == date &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, type, amount, category, date, note);
}
