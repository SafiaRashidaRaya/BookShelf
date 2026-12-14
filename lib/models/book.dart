import 'dart:convert';

/// Model & aturan logika buku. File ini sengaja tidak bergantung pada
/// Flutter agar logika progres/status mudah diuji.

enum ReadingStatus {
  wantToRead('want_to_read', 'Ingin Dibaca'),
  reading('reading', 'Sedang Dibaca'),
  completed('completed', 'Selesai'),
  dropped('dropped', 'Dihentikan');

  const ReadingStatus(this.dbValue, this.label);

  /// Nilai yang disimpan di kolom `status` SQLite.
  final String dbValue;

  /// Label yang ditampilkan di UI (Bahasa Indonesia).
  final String label;

  static ReadingStatus fromDb(String? value) => ReadingStatus.values.firstWhere(
    (s) => s.dbValue == value,
    orElse: () => ReadingStatus.wantToRead,
  );
}

enum BookSort {
  newest('Terbaru ditambahkan'),
  oldest('Terlama ditambahkan'),
  titleAsc('Judul A-Z'),
  titleDesc('Judul Z-A'),
  recentlyUpdated('Terakhir diperbarui');

  const BookSort(this.label);
  final String label;
}

class Book {
  final int? id;
  final String title;
  final String author;
  final String? genre;
  final String? description;
  final String? publisher;
  final int? publishYear;
  final int totalPages;
  final int currentPage;
  final ReadingStatus status;
  final double? rating;
  final String? personalNotes;
  final String? coverUrl;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? readingStartedAt;
  final DateTime? completedAt;
  final List<String> shelves;
  final List<String> tags;

  const Book({
    this.id,
    required this.title,
    required this.author,
    this.genre,
    this.description,
    this.publisher,
    this.publishYear,
    required this.totalPages,
    this.currentPage = 0,
    this.status = ReadingStatus.wantToRead,
    this.rating,
    this.personalNotes,
    this.coverUrl,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
    this.readingStartedAt,
    this.completedAt,
    this.shelves = const [],
    this.tags = const [],
  });

  // ---------------------------------------------------------------------
  // Progres
  // ---------------------------------------------------------------------

  /// progress = (currentPage / totalPages) x 100
  /// - Completed selalu 100%
  /// - Want to Read selalu 0%
  double get progressPercent {
    if (status == ReadingStatus.completed) return 100;
    if (status == ReadingStatus.wantToRead || totalPages <= 0) return 0;
    return (currentPage / totalPages * 100).clamp(0, 100).toDouble();
  }

  /// Nilai 0.0 - 1.0 untuk progress bar.
  double get progressFraction => progressPercent / 100;

  // ---------------------------------------------------------------------
  // Aturan perubahan status & halaman
  // ---------------------------------------------------------------------

  /// Mengubah status dan menyesuaikan halaman agar konsisten.
  Book withStatus(ReadingStatus newStatus, {DateTime? now}) {
    var page = currentPage;
    switch (newStatus) {
      case ReadingStatus.completed:
        page = totalPages;
        break;
      case ReadingStatus.wantToRead:
        page = 0;
        break;
      case ReadingStatus.reading:
        // Buku yang sebelumnya selesai dibaca dimulai lagi dari awal.
        if (page >= totalPages) page = 0;
        break;
      case ReadingStatus.dropped:
        break;
    }
    final stamp = now ?? DateTime.now();
    return copyWith(
      status: newStatus,
      currentPage: page,
      updatedAt: stamp,
      readingStartedAt: newStatus == ReadingStatus.reading ? (readingStartedAt ?? stamp) : readingStartedAt,
      completedAt: newStatus == ReadingStatus.completed ? stamp : (newStatus == ReadingStatus.reading ? null : completedAt),
    );
  }

  /// Memperbarui halaman terakhir. Nilai dibatasi 0..totalPages.
  /// Mencapai halaman terakhir otomatis mengubah status menjadi Completed.
  Book withCurrentPage(int page, {DateTime? now}) {
    final p = page.clamp(0, totalPages).toInt();
    var newStatus = status;
    if (p >= totalPages) {
      newStatus = ReadingStatus.completed;
    } else if (status == ReadingStatus.completed) {
      newStatus = ReadingStatus.reading;
    } else if (status == ReadingStatus.wantToRead && p > 0) {
      newStatus = ReadingStatus.reading;
    }
    return copyWith(
      currentPage: p,
      status: newStatus,
      updatedAt: now ?? DateTime.now(),
      readingStartedAt: newStatus == ReadingStatus.reading ? (readingStartedAt ?? now ?? DateTime.now()) : readingStartedAt,
      completedAt: newStatus == ReadingStatus.completed ? (completedAt ?? now ?? DateTime.now()) : null,
    );
  }

  /// Menjamin invarian data (dipanggil setelah form edit, mis. jumlah
  /// halaman diubah lebih kecil dari halaman yang sudah dibaca).
  Book normalized() {
    if (status == ReadingStatus.completed) {
      return copyWith(currentPage: totalPages);
    }
    if (status == ReadingStatus.wantToRead) {
      return copyWith(currentPage: 0);
    }
    return withCurrentPage(currentPage, now: updatedAt);
  }

  // ---------------------------------------------------------------------
  // Serialisasi SQLite
  // ---------------------------------------------------------------------

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'title': title,
    'author': author,
    'genre': genre,
    'description': description,
    'publisher': publisher,
    'publish_year': publishYear,
    'total_pages': totalPages,
    'current_page': currentPage,
    'status': status.dbValue,
    'rating': rating,
    'personal_notes': personalNotes,
    'cover_url': coverUrl,
    'is_favorite': isFavorite ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'reading_started_at': readingStartedAt?.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'shelves': jsonEncode(shelves),
    'tags': jsonEncode(tags),
  };

  factory Book.fromMap(Map<String, Object?> map) {
    final now = DateTime.now();
    return Book(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      author: (map['author'] as String?) ?? '',
      genre: map['genre'] as String?,
      description: map['description'] as String?,
      publisher: map['publisher'] as String?,
      publishYear: (map['publish_year'] as num?)?.toInt(),
      totalPages: (map['total_pages'] as num?)?.toInt() ?? 1,
      currentPage: (map['current_page'] as num?)?.toInt() ?? 0,
      status: ReadingStatus.fromDb(map['status'] as String?),
      rating: (map['rating'] as num?)?.toDouble(),
      personalNotes: map['personal_notes'] as String?,
      coverUrl: map['cover_url'] as String?,
      isFavorite: ((map['is_favorite'] as num?)?.toInt() ?? 0) == 1,
      createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ?? now,
      updatedAt: DateTime.tryParse((map['updated_at'] as String?) ?? '') ?? now,
      readingStartedAt: DateTime.tryParse((map['reading_started_at'] as String?) ?? ''),
      completedAt: DateTime.tryParse((map['completed_at'] as String?) ?? ''),
      shelves: _decodeStringList(map['shelves']),
      tags: _decodeStringList(map['tags']),
    );
  }

  static List<String> _decodeStringList(Object? value) {
    if (value is! String || value.isEmpty) return const [];
    try { return (jsonDecode(value) as List).whereType<String>().toList(); } catch (_) { return const []; }
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    String? genre,
    String? description,
    String? publisher,
    int? publishYear,
    int? totalPages,
    int? currentPage,
    ReadingStatus? status,
    double? rating,
    bool clearRating = false,
    String? personalNotes,
    bool clearNotes = false,
    String? coverUrl,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? readingStartedAt,
    bool clearReadingStartedAt = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    List<String>? shelves,
    List<String>? tags,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      genre: genre ?? this.genre,
      description: description ?? this.description,
      publisher: publisher ?? this.publisher,
      publishYear: publishYear ?? this.publishYear,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      status: status ?? this.status,
      rating: clearRating ? null : (rating ?? this.rating),
      personalNotes: clearNotes ? null : (personalNotes ?? this.personalNotes),
      coverUrl: coverUrl ?? this.coverUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      readingStartedAt: clearReadingStartedAt ? null : (readingStartedAt ?? this.readingStartedAt),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      shelves: shelves ?? this.shelves,
      tags: tags ?? this.tags,
    );
  }
}
