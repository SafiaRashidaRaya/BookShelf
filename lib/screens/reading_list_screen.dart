import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../utils/dialogs.dart';
import '../utils/navigation.dart';
import '../widgets/app_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_indicator.dart';
import '../widgets/status_chip.dart';

/// Daftar bacaan dikelompokkan per status. Data sama dengan koleksi buku.
class ReadingListScreen extends StatelessWidget {
  const ReadingListScreen({super.key});

  static const _emptyMessages = {
    ReadingStatus.wantToRead: 'Belum ada buku di daftar ingin dibaca.',
    ReadingStatus.reading: 'Kamu belum sedang membaca buku apa pun.',
    ReadingStatus.completed: 'Belum ada buku yang selesai dibaca.',
    ReadingStatus.dropped: 'Tidak ada buku yang dihentikan.',
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();
    return DefaultTabController(
      length: ReadingStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Daftar Bacaan'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final s in ReadingStatus.values)
                Tab(text: '${s.label} (${provider.booksWithStatus(s).length})'),
            ],
          ),
        ),
        body: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  for (final s in ReadingStatus.values)
                    _StatusList(
                      status: s,
                      books: provider.booksWithStatus(s),
                      emptyMessage: _emptyMessages[s]!,
                    ),
                ],
              ),
      ),
    );
  }
}

class _StatusList extends StatelessWidget {
  final ReadingStatus status;
  final List<Book> books;
  final String emptyMessage;

  const _StatusList({
    required this.status,
    required this.books,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return EmptyState(
        icon: StatusStyle.icon(status),
        title: status.label,
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: books.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _ReadingTile(book: books[i]),
    );
  }
}

class _ReadingTile extends StatelessWidget {
  final Book book;
  const _ReadingTile({required this.book});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final page = book.status == ReadingStatus.completed
        ? book.totalPages
        : book.currentPage;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => openBookDetail(context, book.id!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(
                url: book.coverUrl,
                title: book.title,
                width: 54,
                height: 78,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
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
                    const SizedBox(height: 10),
                    ReadingProgressBar(fraction: book.progressFraction),
                    const SizedBox(height: 4),
                    Text(
                      'Halaman $page dari ${book.totalPages}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => showProgressDialog(context, book),
                icon: const Icon(Icons.bookmark_added_outlined, size: 18),
                label: const Text('Halaman'),
              ),
              OutlinedButton.icon(
                onPressed: () => showStatusSheet(context, book),
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: const Text('Status'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
