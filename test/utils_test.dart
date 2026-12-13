import 'package:duwitku/models/transaction.dart';
import 'package:duwitku/models/year_month.dart';
import 'package:duwitku/repositories/rate_repository.dart';
import 'package:duwitku/utils/app_strings.dart';
import 'package:duwitku/utils/formatters.dart';
import 'package:duwitku/utils/transaction_calculator.dart';
import 'package:duwitku/utils/transaction_validator.dart';
import 'package:duwitku/views/widgets/form_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_repositories.dart';

void main() {
  group('CurrencyFormatter', () {
    test('format Rupiah dengan titik ribuan', () {
      expect(CurrencyFormatter.formatRp(1250000), 'Rp 1.250.000');
      expect(CurrencyFormatter.formatRp(0), 'Rp 0');
      expect(CurrencyFormatter.formatRp(-5000), '-Rp 5.000');
    });

    test('tanda + untuk pemasukan, - untuk pengeluaran', () {
      expect(CurrencyFormatter.formatRpWithSign(50000, isIncome: true), '+ Rp 50.000');
      expect(CurrencyFormatter.formatRpWithSign(20000, isIncome: false), '- Rp 20.000');
    });
  });

  test('input nominal: ambil angka saja, buang nol di depan, maks 12 digit', () {
    expect(ThousandsSeparatorFormatter.digitsOf('1.500.000'), '1500000');
    expect(ThousandsSeparatorFormatter.digitsOf('00500'), '500');
    expect(ThousandsSeparatorFormatter.digitsOf('1234567890123'), '123456789012');
  });

  test('YearMonth melewati batas tahun', () {
    expect(const YearMonth(2026, 1).minusMonths(1), const YearMonth(2025, 12));
    expect(const YearMonth(2026, 12).plusMonths(1), const YearMonth(2027, 1));
  });

  group('TransactionValidator', () {
    test('nominal', () {
      expect(TransactionValidator.validateAmount(''), AppStrings.validationAmountRequired);
      expect(TransactionValidator.validateAmount('0'), AppStrings.validationAmountRequired);
      expect(TransactionValidator.validateAmount('1000000000000'), AppStrings.validationAmountMax);
      expect(TransactionValidator.validateAmount('25000'), isNull);
    });

    test('kategori wajib dan harus sesuai jenis', () {
      expect(TransactionValidator.validateCategory(null, TransactionType.expense), isNotNull);
      expect(TransactionValidator.validateCategory(Category.salary, TransactionType.expense), isNotNull);
      expect(TransactionValidator.validateCategory(Category.food, TransactionType.expense), isNull);
    });

    test('tanggal tidak boleh di masa depan', () {
      final today = DateTime(2026, 10, 10);
      expect(TransactionValidator.validateDate(DateTime(2026, 10, 11), today), isNotNull);
      expect(TransactionValidator.validateDate(today, today), isNull);
    });

    test('catatan maksimal 100 karakter', () {
      expect(TransactionValidator.validateNote('a' * 101), isNotNull);
      expect(TransactionValidator.validateNote('a' * 100), isNull);
    });
  });

  group('TransactionCalculator', () {
    final data = [
      makeTransaction(id: 1, type: TransactionType.income, amount: 100000, category: Category.salary, date: DateTime(2026, 10, 1), note: 'Gaji'),
      makeTransaction(id: 2, amount: 30000, category: Category.food, date: DateTime(2026, 10, 2), note: 'Makan siang'),
      makeTransaction(id: 3, amount: 10000, category: Category.transport, date: DateTime(2026, 10, 2)),
      makeTransaction(id: 4, amount: 50000, category: Category.food, date: DateTime(2026, 9, 30)),
    ];

    test('saldo total', () => expect(TransactionCalculator.totalBalance(data), 10000));

    test('ringkasan bulan Oktober', () {
      final summary = TransactionCalculator.monthSummary(data, const YearMonth(2026, 10));
      expect(summary.totalIncome, 100000);
      expect(summary.totalExpense, 40000);
    });

    test('filter jenis dan pencarian catatan', () {
      expect(TransactionCalculator.filter(data, TransactionType.income, '').map((t) => t.id), [1]);
      expect(TransactionCalculator.filter(data, null, 'MAKAN').map((t) => t.id), [2]);
    });

    test('pengeluaran per kategori urut terbesar + persentase', () {
      final totals = TransactionCalculator.expenseByCategory(data, const YearMonth(2026, 10));
      expect(totals.map((t) => t.category), [Category.food, Category.transport]);
      expect(totals.first.percent, closeTo(0.75, 0.0001));
    });

    test('kelompok per tanggal, terbaru di atas', () {
      final groups = TransactionCalculator.groupByDate(data);
      expect(groups.map((g) => g.date), [DateTime(2026, 10, 2), DateTime(2026, 10, 1), DateTime(2026, 9, 30)]);
      expect(groups.first.dayTotal, -40000);
    });
  });

  test('parse JSON kurs: dibalik ke Rupiah, nilai nol diabaikan', () {
    final result = RateRepository.parseRates({
      'date': '2026-10-02',
      'rates': {'USD': 0.0000625, 'EUR': 0},
    });
    expect(result.date, DateTime(2026, 10, 2));
    expect(result.rates.single.currencyCode, 'USD');
    expect(result.rates.single.rateToIdr, closeTo(16000, 0.001));
  });
}
