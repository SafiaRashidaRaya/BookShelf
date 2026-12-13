import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../utils/dialogs.dart';
import '../utils/navigation.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_state.dart';

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key});

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();
    final books = provider.filteredBooks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Koleksi Buku'),
        actions: [
          PopupMenuButton<BookSort>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort_rounded),
            initialValue: provider.sort,
            onSelected: provider.setSort,
            itemBuilder: (_) => [
              for (final s in BookSort.values)
                if (s != BookSort.recentlyUpdated)
                  CheckedPopupMenuItem(
                    value: s,
                    checked: s == provider.sort,
                    child: Text(s.label),
                  ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah buku',
        onPressed: () => openBookForm(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // ---- Pencarian real-time ----
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari judul atau penulis...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearch('');
                        },
                      ),
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // ---- Filter status ----
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip(
                  'Semua status',
                  provider.statusFilter == null,
                  () => provider.setStatusFilter(null),
                ),
                for (final s in ReadingStatus.values)
                  _chip(
                    s.label,
                    provider.statusFilter == s,
                    () => provider.setStatusFilter(s),
                  ),
              ],
            ),
          ),
          // ---- Filter genre ----
          if (provider.genres.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _chip(
                    'Semua genre',
                    provider.genreFilter == null,
                    () => provider.setGenreFilter(null),
                  ),
                  for (final g in provider.genres)
                    _chip(
                      g,
                      provider.genreFilter == g,
                      () => provider.setGenreFilter(g),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Expanded(child: _buildList(context, provider, books)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );

  Widget _buildList(
    BuildContext context,
    BookProvider provider,
    List<Book> books,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.allBooks.isEmpty) {
      return EmptyState(
        icon: Icons.menu_book_rounded,
        title: 'Belum ada buku',
        message: 'Tambahkan buku pertamamu untuk mulai membangun koleksi.',
        actionLabel: 'Tambah Buku',
        onAction: () => openBookForm(context),
      );
    }
    if (books.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Buku tidak ditemukan',
        message: 'Coba kata kunci lain atau hapus filter yang sedang aktif.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      itemCount: books.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final book = books[i];
        return BookCard(
          book: book,
          onTap: () => openBookDetail(context, book.id!),
          onEdit: () => openBookForm(context, book: book),
          onDelete: () => confirmDeleteBook(context, book),
        );
      },
    );
  }
}
