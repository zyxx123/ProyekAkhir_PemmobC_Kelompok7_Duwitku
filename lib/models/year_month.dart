/// Representasi bulan kalender (setara `java.time.YearMonth`).
class YearMonth implements Comparable<YearMonth> {
  const YearMonth(this.year, this.month);

  factory YearMonth.from(DateTime date) => YearMonth(date.year, date.month);

  final int year;
  final int month; // 1..12

  /// DateTime menormalkan bulan 0 / 13 ke tahun sebelumnya / berikutnya.
  YearMonth plusMonths(int months) => YearMonth.from(DateTime(year, month + months));

  YearMonth minusMonths(int months) => plusMonths(-months);

  DateTime get firstDay => DateTime(year, month, 1);

  /// Hari ke-0 bulan berikutnya = hari terakhir bulan ini.
  DateTime get lastDay => DateTime(year, month + 1, 0);

  bool contains(DateTime date) => date.year == year && date.month == month;

  @override
  int compareTo(YearMonth other) => (year * 12 + month) - (other.year * 12 + other.month);

  bool operator <(YearMonth other) => compareTo(other) < 0;
  bool operator <=(YearMonth other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) => other is YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
