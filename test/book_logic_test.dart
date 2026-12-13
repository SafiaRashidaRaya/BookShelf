import 'package:flutter_test/flutter_test.dart';
import 'package:bookshelf/models/book.dart';

Book make({
  int total = 200,
  int current = 0,
  ReadingStatus status = ReadingStatus.wantToRead,
}) {
  final t = DateTime(2026, 1, 1);
  return Book(
    id: 1,
    title: 'Laskar Pelangi',
    author: 'Andrea Hirata',
    genre: 'Novel',
    totalPages: total,
    currentPage: current,
    status: status,
    createdAt: t,
    updatedAt: t,
  );
}

void main() {
  group('Progres membaca', () {
    test('rumus progress = currentPage / totalPages x 100', () {
      final b = make(total: 200, current: 50, status: ReadingStatus.reading);
      expect(b.progressPercent, 25.0);
    });

    test('Want to Read selalu 0%', () {
      expect(make(current: 0).progressPercent, 0.0);
    });

    test('Completed selalu 100%', () {
      expect(make(status: ReadingStatus.completed).progressPercent, 100.0);
    });
  });

  group('Aturan halaman', () {
    test('currentPage tidak boleh kurang dari 0', () {
      final b = make(
        status: ReadingStatus.reading,
        current: 10,
      ).withCurrentPage(-5);
      expect(b.currentPage, 0);
    });

    test('currentPage tidak boleh lebih besar dari totalPages', () {
      final b = make(status: ReadingStatus.reading).withCurrentPage(9999);
      expect(b.currentPage, 200);
    });

    test('mencapai halaman terakhir otomatis Completed', () {
      final b = make(status: ReadingStatus.reading).withCurrentPage(200);
      expect(b.status, ReadingStatus.completed);
      expect(b.progressPercent, 100.0);
    });

    test('Want to Read + halaman > 0 berubah menjadi Reading', () {
      final b = make().withCurrentPage(30);
      expect(b.status, ReadingStatus.reading);
      expect(b.currentPage, 30);
    });

    test('Completed lalu halaman dikurangi kembali menjadi Reading', () {
      final b = make(
        status: ReadingStatus.completed,
        current: 200,
      ).withCurrentPage(100);
      expect(b.status, ReadingStatus.reading);
      expect(b.progressPercent, 50.0);
    });

    test('Dropped tetap Dropped saat halaman diubah', () {
      final b = make(
        status: ReadingStatus.dropped,
        current: 40,
      ).withCurrentPage(60);
      expect(b.status, ReadingStatus.dropped);
      expect(b.currentPage, 60);
    });
  });

  group('Perubahan status', () {
    test('ke Completed -> halaman = total, progres 100%', () {
      final b = make(
        current: 20,
        status: ReadingStatus.reading,
      ).withStatus(ReadingStatus.completed);
      expect(b.currentPage, 200);
      expect(b.progressPercent, 100.0);
    });

    test('ke Want to Read -> halaman direset ke 0', () {
      final b = make(
        current: 80,
        status: ReadingStatus.reading,
      ).withStatus(ReadingStatus.wantToRead);
      expect(b.currentPage, 0);
      expect(b.progressPercent, 0.0);
    });

    test('Completed ke Reading mulai ulang dari 0', () {
      final b = make(
        status: ReadingStatus.completed,
        current: 200,
      ).withStatus(ReadingStatus.reading);
      expect(b.currentPage, 0);
    });

    test('ke Dropped mempertahankan halaman terakhir', () {
      final b = make(
        current: 80,
        status: ReadingStatus.reading,
      ).withStatus(ReadingStatus.dropped);
      expect(b.currentPage, 80);
      expect(b.progressPercent, 40.0);
    });
  });

  group('normalized (setelah edit)', () {
    test('total halaman diperkecil di bawah halaman terbaca', () {
      final b = make(
        total: 50,
        current: 120,
        status: ReadingStatus.reading,
      ).normalized();
      expect(b.currentPage, 50);
      expect(b.status, ReadingStatus.completed);
    });
  });

  group('Rating & catatan', () {
    test('rating dapat dihapus (null)', () {
      final rated = make().copyWith(rating: 4);
      expect(rated.rating, 4.0);
      expect(rated.copyWith(clearRating: true).rating, null);
    });

    test('catatan dapat dihapus', () {
      final noted = make().copyWith(personalNotes: 'Bagus');
      expect(noted.personalNotes, 'Bagus');
      expect(noted.copyWith(clearNotes: true).personalNotes, null);
    });
  });

  group('Serialisasi SQLite', () {
    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final b = make(
        current: 77,
        status: ReadingStatus.reading,
      ).copyWith(rating: 5, personalNotes: 'Catatan', isFavorite: true);
      final back = Book.fromMap(b.toMap());
      expect(back.title, b.title);
      expect(back.author, b.author);
      expect(back.totalPages, 200);
      expect(back.currentPage, 77);
      expect(back.status, ReadingStatus.reading);
      expect(back.rating, 5.0);
      expect(back.personalNotes, 'Catatan');
      expect(back.isFavorite, true);
      expect(back.createdAt, b.createdAt);
    });

    test('status tidak dikenal dibaca sebagai Want to Read', () {
      expect(ReadingStatus.fromDb('aneh'), ReadingStatus.wantToRead);
    });
  });
}
