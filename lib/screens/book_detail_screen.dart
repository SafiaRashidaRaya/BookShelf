import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../utils/dialogs.dart';
import '../utils/navigation.dart';
import '../widgets/app_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/progress_indicator.dart';
import '../widgets/rating_stars.dart';
import '../widgets/status_chip.dart';

class BookDetailScreen extends StatelessWidget {
  final int bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    // Selalu membaca dari Provider agar perubahan langsung terlihat.
    final provider = context.watch<BookProvider>();
    final book = provider.byId(bookId);

    if (book == null) {
      // Buku sudah dihapus: layar kosong sesaat sebelum ditutup.
      return Scaffold(appBar: AppBar());
    }

    final textTheme = Theme.of(context).textTheme;
    final genre = (book.genre ?? '').trim();
    final description = (book.description ?? '').trim();
    final notes = (book.personalNotes ?? '').trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(
            tooltip: book.isFavorite
                ? 'Hapus dari favorit'
                : 'Tambah ke favorit',
            icon: Icon(
              book.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: book.isFavorite ? const Color(0xFFFFB3D9) : null,
            ),
            onPressed: () => provider.toggleFavorite(book.id!),
          ),
          IconButton(
            tooltip: 'Edit buku',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => openBookForm(context, book: book),
          ),
          IconButton(
            tooltip: 'Hapus buku',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final deleted = await confirmDeleteBook(context, book);
              if (deleted) navigator.pop();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Center(
              child: BookCover(
                url: book.coverUrl,
                title: book.title,
                width: 140,
                height: 200,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              book.title,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              book.author,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusChip(status: book.status),
                if (genre.isNotEmpty)
                  Chip(
                    label: Text(genre),
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.category_outlined, size: 16),
                  ),
                for (final shelf in book.shelves)
                  Chip(label: Text(shelf), avatar: const Icon(Icons.auto_awesome_mosaic_rounded, size: 16), visualDensity: VisualDensity.compact),
                for (final tag in book.tags)
                  Chip(label: Text('#$tag'), avatar: const Icon(Icons.sell_outlined, size: 16), visualDensity: VisualDensity.compact),
              ],
            ),
            if (book.readingStartedAt != null || book.completedAt != null) ...[
              AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Timeline membaca', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (book.readingStartedAt != null)
                  ListTile(contentPadding: EdgeInsets.zero, dense: true, leading: const Icon(Icons.play_circle_outline),
                    title: const Text('Mulai membaca'), subtitle: Text(DateFormat('d MMMM yyyy', 'id_ID').format(book.readingStartedAt!))),
                if (book.completedAt != null)
                  ListTile(contentPadding: EdgeInsets.zero, dense: true, leading: const Icon(Icons.check_circle_outline),
                    title: const Text('Selesai membaca'), subtitle: Text(DateFormat('d MMMM yyyy', 'id_ID').format(book.completedAt!))),
              ])),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),

            // ---- Progres ----
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Progres membaca',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ReadingProgressBar(fraction: book.progressFraction),
                  const SizedBox(height: 8),
                  Text(
                    'Halaman ${book.status == ReadingStatus.completed ? book.totalPages : book.currentPage}'
                    ' dari ${book.totalPages}',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => showStatusSheet(context, book),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: const Text('Ubah status'),
                      ),
                      FilledButton.icon(
                        onPressed: () => showProgressDialog(context, book),
                        icon: const Icon(Icons.bookmark_added_outlined),
                        label: const Text('Update halaman'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ---- Rating ----
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rating',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.rating == null
                              ? 'Belum diberi rating. Ketuk bintang untuk menilai.'
                              : '${book.rating!.round()} dari 5 bintang',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  RatingStars(
                    rating: book.rating,
                    size: 28,
                    onChanged: (r) => provider.setRating(book.id!, r),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ---- Tentang buku ----
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tentang buku',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description.isEmpty ? 'Belum ada deskripsi.' : description,
                    style: textTheme.bodyMedium,
                  ),
                  const Divider(height: 24),
                  _InfoRow('Jumlah halaman', '${book.totalPages}'),
                  if ((book.publisher ?? '').trim().isNotEmpty)
                    _InfoRow('Penerbit', book.publisher!.trim()),
                  if (book.publishYear != null)
                    _InfoRow('Tahun terbit', '${book.publishYear}'),
                  _InfoRow(
                    'Ditambahkan',
                    DateFormat('d MMM yyyy', 'id_ID').format(book.createdAt),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ---- Catatan pribadi ----
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Catatan pribadi',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => showNotesDialog(context, book),
                        icon: Icon(
                          notes.isEmpty ? Icons.add : Icons.edit_outlined,
                          size: 18,
                        ),
                        label: Text(notes.isEmpty ? 'Tambah' : 'Edit'),
                      ),
                    ],
                  ),
                  Text(
                    notes.isEmpty ? 'Belum ada catatan.' : notes,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
