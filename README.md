# 📚 BookShelf

**BookShelf** merupakan aplikasi mobile berbasis Flutter yang dirancang untuk membantu pengguna mengelola koleksi buku sekaligus memantau kebiasaan membaca. Aplikasi ini menyediakan fitur pencatatan buku, progres membaca, pengingat harian, serta pencapaian membaca agar aktivitas membaca menjadi lebih teratur dan menyenangkan.

Project ini dibuat untuk memenuhi tugas **Evaluasi Akhir Semester (EAS) mata kuliah Pemrograman Perangkat Bergerak (PPB)**.

## 👥 Anggota Kelompok

1. Rokhmatul Ilma Khanifa - 5053251001
2. Safia Rashida Raya - 5053251026

## ✨ Fitur Aplikasi

### 1. Manajemen Buku
- Menambahkan buku ke koleksi.
- Mengedit informasi buku.
- Mengelola status membaca buku.
- Melihat detail buku dan progres membaca.

### 2. Reading Streak
- Mencatat aktivitas membaca harian.
- Memantau konsistensi membaca.
- Menampilkan jumlah hari berturut-turut pengguna membaca.

### 3. Reading Timeline
- Mencatat tanggal mulai membaca.
- Mencatat tanggal selesai membaca.
- Melihat riwayat waktu membaca buku.

### 4. Daily Reading Reminder
- Mengatur pengingat membaca harian.
- Menentukan waktu pengingat.
- Mengaktifkan atau menonaktifkan notifikasi.

### 5. Custom Shelves & Tags
- Mengelompokkan buku berdasarkan rak khusus.
- Menambahkan tag untuk mengategorikan buku.
- Mempermudah pengelolaan koleksi bacaan.

### 6. Reading Wrapped
- Menampilkan rangkuman aktivitas membaca tahunan.
- Melihat statistik buku yang telah dibaca.
- Meninjau pencapaian membaca selama satu tahun.

### 7. Achievements & Badges
- Mendapatkan lencana berdasarkan aktivitas membaca.
- Memantau pencapaian dan target membaca.

## 🛠️ Teknologi yang Digunakan

- **Flutter** – Framework pengembangan aplikasi mobile.
- **Dart** – Bahasa pemrograman.
- **SQLite** – Penyimpanan data buku secara lokal.
- **SharedPreferences** – Penyimpanan preferensi dan aktivitas membaca.
- **Flutter Local Notifications** – Pengelolaan pengingat membaca.
- **Provider** – State management.

## 📱 Cara Menjalankan Aplikasi

Pastikan Flutter SDK dan Android SDK sudah terpasang.

1. Clone repository:

   ```bash
   git clone [URL_REPOSITORY]
   ```

2. Masuk ke direktori project:

   ```bash
   cd BookShelf
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Jalankan aplikasi:

   ```bash
   flutter run
   ```

## 📦 Build APK

Untuk membuat APK release, jalankan:

```bash
flutter build apk --release
```

File APK akan tersimpan di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 📂 Struktur Project

```text
BookShelf/
├── android/
├── assets/
├── lib/
│   ├── database/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   └── main.dart
├── test/
├── pubspec.yaml
└── README.md
```

## 🎯 Tujuan Pengembangan

BookShelf dikembangkan untuk memberikan pengalaman membaca yang lebih terorganisasi melalui pengelolaan koleksi buku, pencatatan progres, pengingat membaca, dan sistem pencapaian. Dengan adanya aplikasi ini, pengguna diharapkan dapat membangun kebiasaan membaca yang lebih konsisten.

---

**BookShelf – Keep Reading, Keep Growing! 📖**
