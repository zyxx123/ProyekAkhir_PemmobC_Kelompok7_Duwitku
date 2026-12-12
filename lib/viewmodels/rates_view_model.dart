import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/exchange_rate.dart';
import '../repositories/rate_repository.dart';
import '../utils/app_strings.dart';

/// ViewModel Kurs: memuat kurs dari internet dan mengonversi nominal Rupiah.
class RatesViewModel extends ChangeNotifier {
  RatesViewModel(this._repository) {
    loadRates();
  }

  final RateRepository _repository;

  bool isLoading = true;
  String? errorMessage; // terisi bila gagal memuat
  RatesResult? result;
  String amountInput = '100000'; // nominal Rupiah (angka saja)

  /// Hasil konversi nominal Rupiah ke mata uang [rate]. Contoh: 100.000 / 16.000 = 6,25 USD
  double convert(ExchangeRate rate) => (int.tryParse(amountInput) ?? 0) / rate.rateToIdr;

  // ---------- Aksi dari View ----------
  Future<void> loadRates() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      result = await _repository.getRates();
    } on RateException catch (e) {
      errorMessage = e.message;
    } catch (_) {
      errorMessage = AppStrings.errorGeneric;
    }
    isLoading = false;
    notifyListeners();
  }

  void changeAmount(String digits) {
    amountInput = digits;
    notifyListeners();
  }
}
