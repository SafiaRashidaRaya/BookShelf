# BookShelf



## Fitur kebiasaan membaca (integrasi)

- Reading streak mengambil hari aktif dari check-in dan aktivitas membaca nyata (progres halaman bertambah atau status berubah menjadi Sedang Dibaca/Selesai).
- Rak dan tag kustom dapat dibuat dari halaman Kebiasaan, lalu dipilih pada form tambah/edit buku. Relasi disimpan bersama data buku di SQLite.
- Tanggal mulai/selesai tampil di detail buku dan digunakan untuk rekap tahunan.
- Pengingat harian menggunakan notifikasi lokal Android; izin notifikasi diminta saat pengingat diaktifkan.
- Reading Wrapped dan badge menggunakan data koleksi serta hari aktif.

### Menjalankan versi terbaru

Setelah membuka folder project, jalankan:

```bash
flutter clean
flutter pub get
flutter run
```

Versi database dinaikkan ke 3. Data buku lama tetap dipertahankan; kolom rak dan tag ditambahkan melalui migrasi SQLite.
