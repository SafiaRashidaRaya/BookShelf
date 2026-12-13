import 'package:intl/intl.dart';

import '../models/book.dart';
import '../models/reading_stats.dart';
import '../repositories/book_repository.dart';

/// Menyusun [ReadingStats] dari hasil agregasi SQLite (bukan data dummy).
class StatisticsService {
  final BookRepository _repo;
  StatisticsService(this._repo);

  Future<ReadingStats> load({DateTime? now, int months = 6}) async {
    final today = now ?? DateTime.now();
    final statusRaw = await _repo.countByStatus();
    final byStatus = {
      for (final s in ReadingStatus.values) s: statusRaw[s.dbValue] ?? 0,
    };
    final total = byStatus.values.fold<int>(0, (a, b) => a + b);
    final monthRaw = await _repo.completedPerMonth();

    // Susun N bulan terakhir (bulan tanpa data = 0).
    final monthly = <MonthlyCount>[];
    for (var i = months - 1; i >= 0; i--) {
      final d = DateTime(today.year, today.month - i, 1);
      final key = DateFormat('yyyy-MM').format(d);
      monthly.add(
        MonthlyCount(DateFormat('MMM', 'id_ID').format(d), monthRaw[key] ?? 0),
      );
    }

    return ReadingStats(
      totalBooks: total,
      byStatus: byStatus,
      pagesRead: await _repo.sumPagesRead(),
      totalPages: await _repo.sumTotalPages(),
      averageRating: await _repo.averageRating(),
      genreDistribution: await _repo.countByGenre(),
      completedPerMonth: monthly,
    );
  }
}
