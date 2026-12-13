import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/charts.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_indicator.dart';
import '../widgets/stat_tile.dart';
import '../widgets/status_chip.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();
    final stats = provider.stats;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Membaca')),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : stats.totalBooks == 0
          ? const EmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'Belum ada statistik',
              message: 'Statistik akan muncul setelah kamu menambahkan buku ke koleksi.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                StatGrid(
                  tiles: [
                    StatTile(
                      icon: Icons.library_books_rounded,
                      value: '${stats.totalBooks}',
                      label: 'Total buku dimiliki',
                      color: scheme.primary,
                    ),
                    StatTile(
                      icon: StatusStyle.icon(ReadingStatus.completed),
                      value: '${stats.countOf(ReadingStatus.completed)}',
                      label: 'Buku selesai dibaca',
                      color: StatusStyle.color(ReadingStatus.completed),
                    ),
                    StatTile(
                      icon: Icons.auto_stories_rounded,
                      value: '${stats.pagesRead}',
                      label: 'Halaman telah dibaca',
                      color: StatusStyle.color(ReadingStatus.reading),
                    ),
                    StatTile(
                      icon: Icons.star_rounded,
                      value: stats.averageRating == null
                          ? '-'
                          : stats.averageRating!.toStringAsFixed(1),
                      label: 'Rata-rata rating',
                      color: const Color(0xFFF5B301),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                section(
                  'Jumlah buku berdasarkan status',
                  Column(
                    children: [
                      StatusPieChart(stats: stats),
                      const SizedBox(height: 8),
                      for (final s in ReadingStatus.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                StatusStyle.icon(s),
                                size: 18,
                                color: StatusStyle.color(s),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s.label)),
                              Text(
                                '${stats.countOf(s)} buku',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                section(
                  'Distribusi genre',
                  SimpleBarChart(
                    data: stats.genreDistribution.entries.take(8).toList(),
                    color: scheme.primary,
                  ),
                ),
                section(
                  'Buku selesai per bulan (6 bulan terakhir)',
                  SimpleBarChart(
                    data: [
                      for (final m in stats.completedPerMonth)
                        MapEntry(m.label, m.count),
                    ],
                    color: StatusStyle.color(ReadingStatus.completed),
                  ),
                ),
                section(
                  'Progres buku yang sedang dibaca',
                  _ReadingProgressList(
                    books: provider.booksWithStatus(ReadingStatus.reading),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ReadingProgressList extends StatelessWidget {
  final List<Book> books;
  const _ReadingProgressList({required this.books});

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return Text(
        'Tidak ada buku yang sedang dibaca.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Column(
      children: [
        for (final b in books)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                ReadingProgressBar(fraction: b.progressFraction),
                const SizedBox(height: 2),
                Text(
                  '${b.currentPage} / ${b.totalPages} halaman',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
