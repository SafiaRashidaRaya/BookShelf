import 'package:flutter/material.dart';

/// Konstanta global aplikasi.
class AppConstants {
  static const String appName = 'BookShelf';

  /// Saran genre pada form tambah/edit buku.
  static const List<String> genreSuggestions = [
    'Fiksi',
    'Non-Fiksi',
    'Novel',
    'Sains',
    'Teknologi',
    'Sejarah',
    'Biografi',
    'Pengembangan Diri',
    'Bisnis',
    'Agama',
    'Anak-anak',
    'Komik',
  ];

  static const String prefThemeMode = 'theme_mode';
  static const String prefUserName = 'user_name';
  static const String defaultUserName = 'Pembaca';
}

/// Membuat warna transparan tanpa memakai API yang sudah deprecated.
Color alpha(Color color, double opacity) =>
    color.withAlpha((opacity * 255).round().clamp(0, 255));
