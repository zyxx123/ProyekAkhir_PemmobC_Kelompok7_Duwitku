/// Seluruh teks UI dalam Bahasa Indonesia dikumpulkan di sini
/// (pengganti `strings.xml`) agar tidak ada teks hardcode di widget.
abstract final class AppStrings {
  static const appName = 'Duwitku';

  // Bottom Navigation
  static const navHome = 'Beranda';
  static const navTransactions = 'Transaksi';
  static const navStats = 'Statistik';
  static const navRates = 'Kurs';
  static const navAdd = 'Catat';

  // Judul layar
  static const titleHomeGreeting = 'Halo! 👋';
  static const titleTransactions = 'Transaksi';
  static const titleAddTransaction = 'Tambah Transaksi';
  static const titleEditTransaction = 'Edit Transaksi';
  static const titleTransactionDetail = 'Detail Transaksi';
  static const titleStats = 'Statistik';
  static const titleRates = 'Kurs & Konverter';

  // Tipe transaksi
  static const typeIncome = 'Pemasukan';
  static const typeExpense = 'Pengeluaran';

  // Kategori
  static const categoryFood = 'Makan';
  static const categoryTransport = 'Transport';
  static const categoryShopping = 'Belanja';
  static const categoryBills = 'Tagihan';
  static const categoryEntertainment = 'Hiburan';
  static const categoryHealth = 'Kesehatan';
  static const categoryEducation = 'Pendidikan';
  static const categoryOtherExpense = 'Lainnya';
  static const categoryAllowance = 'Uang Saku';
  static const categorySalary = 'Gaji';
  static const categoryBonus = 'Bonus';
  static const categoryOtherIncome = 'Lainnya';

  // Beranda
  static const homeBalanceLabel = 'Saldo kamu';
  static const homeIncomeThisMonth = 'Pemasukan bulan ini';
  static const homeExpenseThisMonth = 'Pengeluaran bulan ini';
  static const homeAddIncome = 'Pemasukan';
  static const homeAddExpense = 'Pengeluaran';
  static const homeRecentTransactions = 'Transaksi terbaru';
  static const homeSeeAll = 'Lihat Semua';
  static const homeMonthCashflow = 'Arus kas bulan ini';

  // Empty / Error
  static const emptyNoTransactions = 'Belum ada transaksi.\nYuk catat yang pertama!';
  static const emptyNoFilterResults = 'Tidak ada transaksi yang cocok.';
  static const emptyNoExpensesThisMonth = 'Belum ada pengeluaran bulan ini.';
  static const errorGeneric = 'Terjadi kesalahan. Coba lagi ya.';
  static const errorNoInternet = 'Tidak bisa memuat kurs.\nCek koneksi internetmu.';
  static const errorTimeout = 'Koneksi terlalu lama.\nCoba lagi ya.';
  static const errorServer = 'Layanan kurs sedang bermasalah.\nCoba lagi nanti.';
  static const errorInvalidData = 'Data kurs tidak valid.';
  static const actionRetry = 'Coba lagi';

  // Form transaksi
  static const formAmountLabel = 'Nominal';
  static const formCategoryLabel = 'Kategori';
  static const formDateLabel = 'Tanggal';
  static const formNoteLabel = 'Catatan';
  static const formNoteHint = 'Opsional, maks 100 karakter';
  static const formSave = 'Simpan Transaksi';
  static const formAmountCardLabel = 'Nominal Transaksi';
  static const formDateCardLabel = 'Tanggal Transaksi';
  static const formNoteCardLabel = 'Catatan (Opsional)';
  static const formNotePlaceholder = 'Makan siang, bensin, gaji...';
  static const formCategoryPlaceholder = 'Pilih Kategori';

  // Validasi
  static const validationAmountRequired = 'Nominal harus lebih dari 0';
  static const validationAmountMax = 'Nominal terlalu besar';
  static const validationCategoryRequired = 'Pilih kategori dulu ya';
  static const validationDateFuture = 'Tanggal tidak boleh di masa depan';
  static const validationNoteMax = 'Maksimal 100 karakter';

  // Detail
  static const detailEdit = 'Edit';
  static const detailDelete = 'Hapus';
  static const detailNoNote = 'Tanpa catatan';
  static const msgTransactionNotFound = 'Transaksi tidak ditemukan';
  static const msgDeleteFailed = 'Gagal menghapus transaksi';

  // Dialog
  static const dialogDeleteTitle = 'Hapus transaksi?';
  static const dialogDeleteMessage = 'Yakin mau hapus transaksi ini?';
  static const dialogDeleteConfirm = 'Hapus';
  static const dialogCancel = 'Batal';
  static const actionDone = 'Selesai';
  static const actionSelect = 'Pilih';

  // Pesan sukses
  static const successSaved = 'Berhasil disimpan 🎉';
  static const successDeleted = 'Transaksi dihapus.';

  // Statistik
  static const statsTotalExpense = 'Total pengeluaran';
  static const expenseByCategory = 'Pengeluaran per kategori';
  static const previousMonth = 'Bulan sebelumnya';
  static const nextMonth = 'Bulan selanjutnya';

  // Kurs
  static const ratesInputLabel = 'Nominal Rupiah';
  static String ratesLastUpdated(String date) => 'Diperbarui: $date';
  static const ratesRefresh = 'Muat ulang';
  static const currencyUsd = 'Dolar Amerika Serikat';
  static const currencyEur = 'Euro';
  static const currencySgd = 'Dolar Singapura';
  static const currencyJpy = 'Yen Jepang';
  static const currencyMyr = 'Ringgit Malaysia';
  static const currencyAud = 'Dolar Australia';

  // Lain-lain
  static const searchHint = 'Cari catatan…';
  static const filterAll = 'Semua';
  static const navigateBack = 'Kembali';
  static const amountPrefix = 'Rp ';
}
