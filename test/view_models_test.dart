import 'package:duwitku/models/exchange_rate.dart';
import 'package:duwitku/models/transaction.dart';
import 'package:duwitku/models/year_month.dart';
import 'package:duwitku/utils/app_strings.dart';
import 'package:duwitku/viewmodels/home_view_model.dart';
import 'package:duwitku/viewmodels/rates_view_model.dart';
import 'package:duwitku/viewmodels/stats_view_model.dart';
import 'package:duwitku/viewmodels/transaction_detail_view_model.dart';
import 'package:duwitku/viewmodels/transaction_form_view_model.dart';
import 'package:duwitku/viewmodels/transaction_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_repositories.dart';

/// Waktu tetap agar hasil test tidak bergantung pada tanggal hari ini.
DateTime fixedNow() => DateTime(2026, 10, 10, 9);

void main() {
  group('HomeViewModel', () {
    test('menghitung saldo, ringkasan bulan ini, dan maks 5 transaksi terbaru', () {
      final repo = FakeTransactionRepository([
        for (var i = 1; i <= 6; i++) makeTransaction(id: i, amount: 1000, date: DateTime(2026, 10, i)),
        makeTransaction(id: 9, type: TransactionType.income, amount: 50000, category: Category.salary, date: DateTime(2026, 9, 1)),
      ]);
      final viewModel = HomeViewModel(repo, now: fixedNow);

      expect(viewModel.balance, 44000);
      expect(viewModel.monthExpense, 6000);
      expect(viewModel.monthIncome, 0);
      expect(viewModel.recentTransactions.length, 5);
    });

    test('ikut ter-update saat ada transaksi baru', () async {
      final repo = FakeTransactionRepository();
      final viewModel = HomeViewModel(repo, now: fixedNow);
      expect(viewModel.recentTransactions, isEmpty);

      await repo.save(makeTransaction());
      expect(viewModel.recentTransactions.length, 1);
    });
  });

  group('TransactionFormViewModel', () {
    test('nilai awal: jenis sesuai tombol yang ditekan, tanggal hari ini', () {
      final viewModel = TransactionFormViewModel(FakeTransactionRepository(), initialType: TransactionType.income, now: fixedNow);
      expect(viewModel.type, TransactionType.income);
      expect(viewModel.date, DateTime(2026, 10, 10));
      expect(viewModel.isEditMode, isFalse);
    });

    test('ganti jenis membuang kategori yang tidak cocok', () {
      final viewModel = TransactionFormViewModel(FakeTransactionRepository(), now: fixedNow);
      viewModel.changeCategory(Category.food);
      viewModel.changeType(TransactionType.income);
      expect(viewModel.category, isNull);
    });

    test('simpan dengan input kosong -> muncul pesan error, tidak tersimpan', () async {
      final repo = FakeTransactionRepository();
      final viewModel = TransactionFormViewModel(repo, now: fixedNow);

      expect(await viewModel.save(), isFalse);
      expect(viewModel.amountError, AppStrings.validationAmountRequired);
      expect(viewModel.categoryError, AppStrings.validationCategoryRequired);
      expect(repo.lastSaved, isNull);
    });

    test('simpan dengan input benar -> tersimpan', () async {
      final repo = FakeTransactionRepository();
      final viewModel = TransactionFormViewModel(repo, now: fixedNow)
        ..changeAmount('25000')
        ..changeCategory(Category.food)
        ..changeNote('  Bakso  ');

      expect(await viewModel.save(), isTrue);
      expect(repo.lastSaved?.amount, 25000);
      expect(repo.lastSaved?.note, 'Bakso');
    });

    test('mode edit mengisi form dengan data lama', () {
      final repo = FakeTransactionRepository([makeTransaction(id: 3, amount: 7000, note: 'Es teh')]);
      final viewModel = TransactionFormViewModel(repo, transactionId: 3, now: fixedNow);
      expect(viewModel.isEditMode, isTrue);
      expect(viewModel.amountInput, '7000');
      expect(viewModel.note, 'Es teh');
    });

    test('mode edit dengan id yang tidak ada -> notFound', () {
      final viewModel = TransactionFormViewModel(FakeTransactionRepository(), transactionId: 99, now: fixedNow);
      expect(viewModel.notFound, isTrue);
    });
  });

  group('TransactionListViewModel', () {
    test('filter jenis dan pencarian', () {
      final repo = FakeTransactionRepository([
        makeTransaction(id: 1, note: 'Makan'),
        makeTransaction(id: 2, type: TransactionType.income, category: Category.salary),
      ]);
      final viewModel = TransactionListViewModel(repo);

      viewModel.selectType(TransactionType.income);
      expect(viewModel.groups.expand((g) => g.items).map((t) => t.id), [2]);

      viewModel.selectType(null);
      viewModel.search('tidak ada');
      expect(viewModel.groups, isEmpty);
      expect(viewModel.hasAnyTransaction, isTrue); // ada data, tapi tidak cocok filter
    });
  });

  group('TransactionDetailViewModel', () {
    test('menampilkan transaksi lalu menghapusnya', () async {
      final repo = FakeTransactionRepository([makeTransaction(id: 1)]);
      final viewModel = TransactionDetailViewModel(repo, 1);
      expect(viewModel.transaction?.id, 1);

      expect(await viewModel.delete(), isTrue);
      expect(repo.getById(1), isNull);
    });

    test('id tidak ada -> transaction null', () {
      final viewModel = TransactionDetailViewModel(FakeTransactionRepository(), 5);
      expect(viewModel.transaction, isNull);
    });
  });

  group('StatsViewModel', () {
    test('mulai dari bulan ini, tidak bisa maju, bisa mundur', () {
      final repo = FakeTransactionRepository([
        makeTransaction(id: 1, amount: 30000, date: DateTime(2026, 10, 2)),
        makeTransaction(id: 2, amount: 20000, category: Category.bills, date: DateTime(2026, 9, 2)),
      ]);
      final viewModel = StatsViewModel(repo, now: fixedNow);
      expect(viewModel.selectedMonth, const YearMonth(2026, 10));
      expect(viewModel.totalExpense, 30000);
      expect(viewModel.canGoNext, isFalse);

      viewModel.nextMonth();
      expect(viewModel.selectedMonth, const YearMonth(2026, 10));

      viewModel.previousMonth();
      expect(viewModel.selectedMonth, const YearMonth(2026, 9));
      expect(viewModel.categoryTotals.single.category, Category.bills);
    });
  });

  group('RatesViewModel', () {
    final rates = RatesResult(
      date: DateTime(2026, 10, 2),
      rates: const [ExchangeRate(currencyCode: 'USD', rateToIdr: 16000)],
    );

    test('berhasil: konversi 100.000 Rupiah = 6,25 USD', () async {
      final repo = FakeRateRepository()..result = rates;
      final viewModel = RatesViewModel(repo);
      await Future<void>.delayed(Duration.zero); // tunggu loadRates selesai

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.convert(rates.rates.single), closeTo(6.25, 0.0001));
    });

    test('gagal: pesan error muncul, coba lagi memanggil ulang', () async {
      final repo = FakeRateRepository();
      final viewModel = RatesViewModel(repo);
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.errorMessage, isNotNull);

      repo.result = rates;
      await viewModel.loadRates();
      expect(viewModel.errorMessage, isNull);
      expect(repo.callCount, 2);
    });
  });
}
