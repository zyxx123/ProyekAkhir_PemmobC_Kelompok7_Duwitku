/// Nilai tukar satu mata uang asing ke Rupiah.
class ExchangeRate {
  const ExchangeRate({required this.currencyCode, required this.rateToIdr});

  final String currencyCode; // contoh: "USD"
  final double rateToIdr; // 1 USD = rateToIdr Rupiah
}

/// Hasil pengambilan kurs dari API: tanggal pembaruan + daftar kurs.
class RatesResult {
  const RatesResult({required this.date, required this.rates});

  final DateTime date;
  final List<ExchangeRate> rates;
}
