# Panduan Video Demonstrasi BookShelf (target 5-7 menit)

Siapkan: aplikasi sudah terpasang di emulator/HP, **database masih kosong** (install baru / clear data),
mode terang aktif, layar direkam (mis. fitur screen record bawaan Android atau Android Studio).

## Urutan demonstrasi

| Waktu | Yang dilakukan | Yang diucapkan / ditunjukkan |
|---|---|---|
| 0:00-0:30 | Buka aplikasi (Dashboard kosong) | Perkenalan: nama, kelas, nama aplikasi. Tunjukkan **empty state** dan 4 menu bottom navigation. |
| 0:30-1:45 | **CREATE** - tekan "Tambah Buku Pertama" | Coba simpan form kosong -> tunjukkan **validasi** (judul, penulis wajib; halaman harus > 0). Isi 3 buku (mis. 1 Ingin Dibaca, 1 Sedang Dibaca, 1 Selesai) dengan genre berbeda. Tunjukkan notifikasi "berhasil ditambahkan". |
| 1:45-2:30 | **READ** - Dashboard & Koleksi | Dashboard: sapaan, 4 angka ringkasan, progres, grafik, buku terbaru. Buka tab Koleksi, ketuk satu buku -> **Detail Buku**. |
| 2:30-3:30 | **Progres, status, rating, catatan** (di Detail Buku) | "Update halaman" ke setengah buku -> progres % berubah. Isi halaman = total -> status **otomatis Selesai** 100%. "Ubah status" ke Dihentikan lalu kembali ke Sedang Dibaca. Beri rating 4 bintang. Tambah catatan pribadi. |
| 3:30-4:00 | **Daftar Bacaan** | Tunjukkan 4 tab per status + jumlahnya. Ubah status/halaman dari sini -> buku berpindah tab (data sama dengan koleksi). |
| 4:00-4:40 | **Pencarian & filter** (tab Koleksi) | Ketik sebagian judul/penulis (hasil berubah real-time). Filter status dan genre, ganti sorting. Hapus filter. |
| 4:40-5:10 | **UPDATE** - Edit buku | Menu titik tiga -> Edit, ubah judul/jumlah halaman, simpan, tunjukkan data berubah di semua halaman. |
| 5:10-5:40 | **Statistik** | Total buku, buku selesai, halaman terbaca, grafik status/genre/per bulan. Sebutkan bahwa angka dihitung dari SQLite. |
| 5:40-6:10 | **DELETE** | Hapus satu buku -> tunjukkan **dialog konfirmasi** -> Batal (data tetap) lalu Hapus (data hilang, statistik ikut berubah). |
| 6:10-6:40 | **Dark mode** | Tombol bulan di Dashboard -> tunjukkan beberapa halaman dalam mode gelap. |
| 6:40-7:00 | **Persistensi** | Lihat skenario di bawah. Penutup singkat. |

## Skenario CRUD (ringkas)
1. **Create:** tambah buku "Laskar Pelangi / Andrea Hirata / 529 halaman" -> muncul di Koleksi & Dashboard.
2. **Read:** buka detail buku -> semua data tampil.
3. **Update:** edit jumlah halaman menjadi 530; update halaman terakhir ke 100 -> progres 19%.
4. **Delete:** hapus buku -> dialog konfirmasi -> buku hilang dari Koleksi, Daftar Bacaan, dan Statistik.

## Skenario uji persistensi data
1. Pastikan minimal 2 buku tersimpan lengkap dengan progres, rating, catatan.
2. Aktifkan Dark Mode.
3. **Tutup aplikasi sepenuhnya** (geser dari recent apps / "Force stop").
4. Buka aplikasi kembali -> tunjukkan semua buku, progres, rating, catatan, dan mode gelap **masih ada**.
5. (Opsional) restart emulator/HP lalu buka lagi.

## Tips
- Gunakan data yang realistis, bicara pelan, dan tunjukkan setiap perubahan di layar.
- Jangan menyebut fitur yang belum kamu coba sendiri.
