import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/reading_stats.dart';
import '../repositories/book_repository.dart';
import '../services/statistics_service.dart';
import '../services/reading_activity_service.dart';

/// State utama aplikasi. Setiap perubahan ditulis ke SQLite lebih dulu,
/// lalu data dimuat ulang sehingga semua halaman langsung ter-update.
class BookProvider extends ChangeNotifier {
  final BookRepository _repo;
  final StatisticsService _statsService;

  BookProvider(this._repo, this._statsService);

  bool _loading = true;
  int _activityRevision = 0;
  int get activityRevision => _activityRevision;
  List<Book> _allBooks = []; // diurutkan dari yang terakhir diperbarui
  List<Book> _filtered = [];
  List<String> _genres = [];
  ReadingStats _stats = ReadingStats.empty();

  String _search = '';
  String? _genreFilter;
  ReadingStatus? _statusFilter;
  BookSort _sort = BookSort.newest;

  bool get isLoading => _loading;
  List<Book> get allBooks => _allBooks;
  List<Book> get filteredBooks => _filtered;
  List<String> get genres => _genres;
  ReadingStats get stats => _stats;
  String get search => _search;
  String? get genreFilter => _genreFilter;
  ReadingStatus? get statusFilter => _statusFilter;
  BookSort get sort => _sort;
  bool get hasActiveFilter =>
      _search.trim().isNotEmpty ||
      _genreFilter != null ||
      _statusFilter != null;

  List<Book> get recentBooks => _allBooks.take(5).toList();

  List<Book> booksWithStatus(ReadingStatus status) =>
      _allBooks.where((b) => b.status == status).toList();

  Book? byId(int id) {
    for (final b in _allBooks) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<void> init() => refresh();

  /// Memuat ulang semua data dari database.
  Future<void> refresh() async {
    _allBooks = await _repo.query(sort: BookSort.recentlyUpdated);
    _genres = await _repo.genres();
    if (_genreFilter != null && !_genres.contains(_genreFilter)) {
      _genreFilter = null; // genre sudah tidak ada
    }
    _filtered = await _queryFiltered();
    _stats = await _statsService.load();
    _loading = false;
    notifyListeners();
  }

  Future<List<Book>> _queryFiltered() => _repo.query(
    search: _search,
    genre: _genreFilter,
    status: _statusFilter,
    sort: _sort,
  );

  // ---------------- Pencarian, filter, sorting ----------------

  Future<void> _reapplyFilters() async {
    _filtered = await _queryFiltered();
    notifyListeners();
  }

  Future<void> setSearch(String value) {
    _search = value;
    return _reapplyFilters();
  }

  Future<void> setGenreFilter(String? genre) {
    _genreFilter = genre;
    return _reapplyFilters();
  }

  Future<void> setStatusFilter(ReadingStatus? status) {
    _statusFilter = status;
    return _reapplyFilters();
  }

  Future<void> setSort(BookSort sort) {
    _sort = sort;
    return _reapplyFilters();
  }

  Future<void> clearFilters() {
    _search = '';
    _genreFilter = null;
    _statusFilter = null;
    return _reapplyFilters();
  }

  // ---------------- CRUD ----------------

  Future<void> addBook(Book book) async {
    await _repo.add(book.normalized());
    if (book.status == ReadingStatus.reading || book.status == ReadingStatus.completed) {
      await ReadingActivityService.recordToday();
      _activityRevision++;
    }
    await refresh();
  }

  Future<void> updateBook(Book book) async {
    await _repo.update(book.normalized());
    await refresh();
  }

  Future<void> deleteBook(int id) async {
    await _repo.delete(id);
    await refresh();
  }

  // ---------------- Aksi pada buku ----------------

  Future<void> _modify(int id, Book Function(Book) change) async {
    final book = await _repo.getById(id);
    if (book == null) return;
    await _repo.update(change(book));
    await refresh();
  }

  Future<void> changeStatus(int id, ReadingStatus status) async {
    await _modify(id, (b) => b.withStatus(status));
    if (status == ReadingStatus.reading || status == ReadingStatus.completed) {
      await ReadingActivityService.recordToday();
      _activityRevision++;
      notifyListeners();
    }
  }

  Future<void> updateProgress(int id, int page) async {
    final before = await _repo.getById(id);
    await _modify(id, (b) => b.withCurrentPage(page));
    if (before != null && page > before.currentPage) {
      await ReadingActivityService.recordToday();
      _activityRevision++;
      notifyListeners();
    }
  }

  /// [rating] null = hapus rating. Nilai dibatasi 1..5.
  Future<void> setRating(int id, int? rating) => _modify(
    id,
    (b) => rating == null
        ? b.copyWith(clearRating: true, updatedAt: DateTime.now())
        : b.copyWith(
            rating: rating.clamp(1, 5).toDouble(),
            updatedAt: DateTime.now(),
          ),
  );

  Future<void> saveNotes(int id, String notes) {
    final clean = notes.trim();
    return _modify(
      id,
      (b) => clean.isEmpty
          ? b.copyWith(clearNotes: true, updatedAt: DateTime.now())
          : b.copyWith(personalNotes: clean, updatedAt: DateTime.now()),
    );
  }

  Future<void> toggleFavorite(int id) => _modify(
    id,
    (b) => b.copyWith(isFavorite: !b.isFavorite, updatedAt: DateTime.now()),
  );
}
