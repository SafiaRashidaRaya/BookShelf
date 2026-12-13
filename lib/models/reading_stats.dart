import 'book.dart';

class MonthlyCount {
  final String label;
  final int count;
  const MonthlyCount(this.label, this.count);
}

/// Hasil perhitungan statistik dari data SQLite.
class ReadingStats {
  final int totalBooks;
  final Map<ReadingStatus, int> byStatus;
  final int pagesRead;
  final int totalPages;
  final double? averageRating;
  final Map<String, int> genreDistribution;
  final List<MonthlyCount> completedPerMonth;

  const ReadingStats({
    required this.totalBooks,
    required this.byStatus,
    required this.pagesRead,
    required this.totalPages,
    required this.averageRating,
    required this.genreDistribution,
    required this.completedPerMonth,
  });

  factory ReadingStats.empty() => const ReadingStats(
    totalBooks: 0,
    byStatus: {},
    pagesRead: 0,
    totalPages: 0,
    averageRating: null,
    genreDistribution: {},
    completedPerMonth: [],
  );

  int countOf(ReadingStatus s) => byStatus[s] ?? 0;

  /// Persentase halaman yang sudah dibaca dari seluruh koleksi (0..1).
  double get overallProgress =>
      totalPages <= 0 ? 0 : (pagesRead / totalPages).clamp(0, 1).toDouble();
}
