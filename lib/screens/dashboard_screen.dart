import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/navigation.dart';
import '../widgets/app_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/charts.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_indicator.dart';
import '../widgets/stat_tile.dart';
import '../widgets/status_chip.dart';

class DashboardScreen extends StatelessWidget {
  /// Dipakai untuk pindah tab dari dalam dashboard (mis. "Lihat semua").
  final ValueChanged<int> onNavigate;
  const DashboardScreen({super.key, required this.onNavigate});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  Future<void> _editName(BuildContext context) async {
    final theme = context.read<ThemeProvider>();
    final controller = TextEditingController(text: theme.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nama kamu'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Masukkan nama',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) await theme.setUserName(name);
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BookProvider>();
    final theme = context.watch<ThemeProvider>();
    final stats = books.stats;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openBookForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Buku'),
      ),
      body: SafeArea(
        child: books.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                children: [
                  // ---- Sapaan + toggle dark mode ----
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _editName(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_greeting()},',
                                style: textTheme.bodyMedium,
                              ),
                              Text(
                                theme.userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: theme.isDark ? 'Mode terang' : 'Mode gelap',
                        onPressed: theme.toggleDark,
                        icon: Icon(
                          theme.isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (stats.totalBooks == 0)
                    SizedBox(
                      height: 380,
                      child: EmptyState(
                        icon: Icons.auto_stories_rounded,
                        title: 'Rak bukumu masih kosong',
                        message:
                            'Mulai dengan menambahkan buku pertama untuk melacak '
                            'progres, rating, dan catatan bacaanmu.',
                        actionLabel: 'Tambah Buku Pertama',
                        onAction: () => openBookForm(context),
                      ),
                    )
                  else ...[
                    StatGrid(
                      tiles: [
                        StatTile(
                          icon: Icons.library_books_rounded,
                          value: '${stats.totalBooks}',
                          label: 'Total buku',
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        StatTile(
                          icon: StatusStyle.icon(ReadingStatus.reading),
                          value: '${stats.countOf(ReadingStatus.reading)}',
                          label: 'Sedang dibaca',
                          color: StatusStyle.color(ReadingStatus.reading),
                        ),
                        StatTile(
                          icon: StatusStyle.icon(ReadingStatus.completed),
                          value: '${stats.countOf(ReadingStatus.completed)}',
                          label: 'Selesai dibaca',
                          color: StatusStyle.color(ReadingStatus.completed),
                        ),
                        StatTile(
                          icon: StatusStyle.icon(ReadingStatus.wantToRead),
                          value: '${stats.countOf(ReadingStatus.wantToRead)}',
                          label: 'Ingin dibaca',
                          color: StatusStyle.color(ReadingStatus.wantToRead),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ---- Ringkasan progres ----
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ringkasan progres membaca',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ReadingProgressBar(fraction: stats.overallProgress),
                          const SizedBox(height: 8),
                          Text(
                            '${stats.pagesRead} dari ${stats.totalPages} halaman '
                            'di seluruh koleksi sudah dibaca',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ---- Grafik ----
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Statistik membaca',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          StatusPieChart(stats: stats),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ---- Buku terbaru ----
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Terakhir dibaca / ditambahkan',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => onNavigate(1),
                          child: const Text('Lihat semua'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final b in books.recentBooks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _RecentTile(book: b),
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final Book book;
  const _RecentTile({required this.book});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => openBookDetail(context, book.id!),
      child: Row(
        children: [
          BookCover(
            url: book.coverUrl,
            title: book.title,
            width: 48,
            height: 68,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                ReadingProgressBar(fraction: book.progressFraction),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
