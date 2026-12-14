import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';

/// Lapisan paling bawah: semua SQL berada di sini (bukan di widget UI).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'bookshelf.db';
  static const int _dbVersion = 3;
  static const String table = 'books';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(path, version: _dbVersion, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        genre TEXT,
        description TEXT,
        publisher TEXT,
        publish_year INTEGER,
        total_pages INTEGER NOT NULL,
        current_page INTEGER DEFAULT 0,
        status TEXT NOT NULL,
        rating REAL,
        personal_notes TEXT,
        cover_url TEXT,
        is_favorite INTEGER DEFAULT 0,
        created_at TEXT,
        updated_at TEXT,
        shelves TEXT NOT NULL DEFAULT '[]',
        tags TEXT NOT NULL DEFAULT '[]'
      )
    ''');
    await db.execute('CREATE INDEX idx_books_status ON $table(status)');
    await db.execute('CREATE INDEX idx_books_genre ON $table(genre)');
    await db.execute('ALTER TABLE $table ADD COLUMN reading_started_at TEXT');
    await db.execute('ALTER TABLE $table ADD COLUMN completed_at TEXT');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $table ADD COLUMN reading_started_at TEXT');
      await db.execute('ALTER TABLE $table ADD COLUMN completed_at TEXT');
    }
    if (oldVersion < 3) {
      await db.execute("ALTER TABLE $table ADD COLUMN shelves TEXT NOT NULL DEFAULT '[]'");
      await db.execute("ALTER TABLE $table ADD COLUMN tags TEXT NOT NULL DEFAULT '[]'");
    }
  }

  // ------------------------------------------------------------------
  // CRUD
  // ------------------------------------------------------------------

  Future<int> insertBook(Book book) async {
    final db = await database;
    return db.insert(table, book.toMap()..remove('id'));
  }

  Future<Book?> getBook(int id) async {
    final db = await database;
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Book.fromMap(rows.first);
  }

  Future<int> updateBook(Book book) async {
    final db = await database;
    return db.update(
      table,
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  Future<int> deleteBook(int id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------------------------------------------
  // Pencarian & filter
  // ------------------------------------------------------------------

  static String _orderBy(BookSort sort) {
    switch (sort) {
      case BookSort.newest:
        return 'created_at DESC, id DESC';
      case BookSort.oldest:
        return 'created_at ASC, id ASC';
      case BookSort.titleAsc:
        return 'title COLLATE NOCASE ASC';
      case BookSort.titleDesc:
        return 'title COLLATE NOCASE DESC';
      case BookSort.recentlyUpdated:
        return 'updated_at DESC, id DESC';
    }
  }

  /// Escape karakter khusus LIKE agar pencarian "50%" atau "a_b" tetap benar.
  static String _escapeLike(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  Future<List<Book>> queryBooks({
    String? search,
    String? genre,
    ReadingStatus? status,
    BookSort sort = BookSort.newest,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];

    final q = search?.trim() ?? '';
    if (q.isNotEmpty) {
      where.add("(title LIKE ? ESCAPE '\\' OR author LIKE ? ESCAPE '\\')");
      final pattern = '%${_escapeLike(q)}%';
      args.addAll([pattern, pattern]);
    }
    if (genre != null && genre.isNotEmpty) {
      where.add('genre = ?');
      args.add(genre);
    }
    if (status != null) {
      where.add('status = ?');
      args.add(status.dbValue);
    }

    final rows = await db.query(
      table,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: _orderBy(sort),
    );
    return rows.map(Book.fromMap).toList();
  }

  Future<List<String>> distinctGenres() async {
    final db = await database;
    final rows = await db.rawQuery(
      "SELECT DISTINCT genre FROM $table "
      "WHERE genre IS NOT NULL AND TRIM(genre) <> '' "
      "ORDER BY genre COLLATE NOCASE",
    );
    return rows.map((r) => r['genre'] as String).toList();
  }

  // ------------------------------------------------------------------
  // Statistik (agregasi langsung di SQL)
  // ------------------------------------------------------------------

  Future<Map<String, int>> countByStatus() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT status, COUNT(*) AS c FROM $table GROUP BY status',
    );
    return {
      for (final r in rows) r['status'] as String: (r['c'] as num).toInt(),
    };
  }

  Future<Map<String, int>> countByGenre() async {
    final db = await database;
    final rows = await db.rawQuery(
      "SELECT COALESCE(NULLIF(TRIM(genre), ''), 'Lainnya') AS g, COUNT(*) AS c "
      'FROM $table GROUP BY g ORDER BY c DESC, g COLLATE NOCASE ASC',
    );
    return {for (final r in rows) r['g'] as String: (r['c'] as num).toInt()};
  }

  /// Total halaman terbaca: buku Completed dihitung penuh, lainnya sesuai
  /// halaman terakhir.
  Future<int> sumPagesRead() async {
    final db = await database;
    final rows = await db.rawQuery(
      "SELECT COALESCE(SUM(CASE WHEN status = 'completed' "
      'THEN total_pages ELSE current_page END), 0) AS s FROM $table',
    );
    return (rows.first['s'] as num).toInt();
  }

  Future<int> sumTotalPages() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(total_pages), 0) AS s FROM $table',
    );
    return (rows.first['s'] as num).toInt();
  }

  Future<double?> averageRating() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT AVG(rating) AS a FROM $table WHERE rating IS NOT NULL',
    );
    return (rows.first['a'] as num?)?.toDouble();
  }

  /// Jumlah buku Completed per bulan (key: "yyyy-MM" dari updated_at).
  Future<Map<String, int>> completedPerMonth() async {
    final db = await database;
    final rows = await db.rawQuery(
      "SELECT substr(updated_at, 1, 7) AS m, COUNT(*) AS c FROM $table "
      "WHERE status = 'completed' GROUP BY m",
    );
    return {for (final r in rows) r['m'] as String: (r['c'] as num).toInt()};
  }
}
