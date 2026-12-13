import '../database/database_helper.dart';
import '../models/book.dart';

/// Perantara antara Provider dan database.
class BookRepository {
  final DatabaseHelper _db;
  BookRepository(this._db);

  Future<int> add(Book book) => _db.insertBook(book);
  Future<Book?> getById(int id) => _db.getBook(id);
  Future<void> update(Book book) async {
    await _db.updateBook(book);
  }

  Future<void> delete(int id) async {
    await _db.deleteBook(id);
  }

  Future<List<Book>> query({
    String? search,
    String? genre,
    ReadingStatus? status,
    BookSort sort = BookSort.newest,
  }) =>
      _db.queryBooks(search: search, genre: genre, status: status, sort: sort);

  Future<List<String>> genres() => _db.distinctGenres();

  // Agregasi untuk statistik
  Future<Map<String, int>> countByStatus() => _db.countByStatus();
  Future<Map<String, int>> countByGenre() => _db.countByGenre();
  Future<int> sumPagesRead() => _db.sumPagesRead();
  Future<int> sumTotalPages() => _db.sumTotalPages();
  Future<double?> averageRating() => _db.averageRating();
  Future<Map<String, int>> completedPerMonth() => _db.completedPerMonth();
}
