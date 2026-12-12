import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/exchange_rate.dart';
import '../utils/app_strings.dart';

/// Error saat memuat kurs, berisi pesan yang ramah untuk pengguna.
class RateException implements Exception {
  const RateException(this.message);
  final String message;
}

/// Mengambil kurs mata uang dari internet (Frankfurter API, gratis tanpa API key).
class RateRepository {
  RateRepository(this._client);

  static const _url = 'https://api.frankfurter.dev/v1/latest?base=IDR&symbols=USD,EUR,SGD,JPY,MYR,AUD';

  final http.Client _client;

  /// Melempar [RateException] bila gagal.
  Future<RatesResult> getRates() async {
    final http.Response response;
    try {
      response = await _client.get(Uri.parse(_url)).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const RateException(AppStrings.errorTimeout);
    } on SocketException {
      throw const RateException(AppStrings.errorNoInternet);
    } on http.ClientException {
      throw const RateException(AppStrings.errorNoInternet);
    }

    if (response.statusCode != 200) throw const RateException(AppStrings.errorServer);

    try {
      return parseRates(jsonDecode(response.body) as Map<String, dynamic>);
    } catch (_) {
      throw const RateException(AppStrings.errorInvalidData);
    }
  }

  /// Contoh JSON: {"date": "2026-12-08", "rates": {"USD": 0.0000625, ...}}
  /// API memberi 1 Rupiah = x USD, jadi dibalik: 1 USD = 1 / x Rupiah.
  static RatesResult parseRates(Map<String, dynamic> json) {
    final rates = <ExchangeRate>[];
    (json['rates'] as Map<String, dynamic>).forEach((code, value) {
      final perRupiah = (value as num).toDouble();
      if (perRupiah > 0) rates.add(ExchangeRate(currencyCode: code, rateToIdr: 1 / perRupiah));
    });
    if (rates.isEmpty) throw const FormatException('Data kurs kosong');
    return RatesResult(date: DateTime.parse(json['date'] as String), rates: rates);
  }
}
