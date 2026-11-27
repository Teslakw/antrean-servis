/// Angka ringkasan satu hari.
class DailySummary {
  const DailySummary({
    required this.inCount,
    required this.doneCount,
    required this.revenue,
  });

  const DailySummary.empty()
      : inCount = 0,
        doneCount = 0,
        revenue = 0;

  /// Servis yang masuk hari itu.
  final int inCount;

  /// Servis yang statusnya menjadi `Selesai` hari itu.
  final int doneCount;

  /// Total biaya final servis yang diambil hari itu.
  final int revenue;

  @override
  String toString() =>
      'DailySummary(in: $inCount, done: $doneCount, revenue: $revenue)';
}
