import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/constants.dart';

/// Tema Material 3: lavender + aksen ungu/violet dengan gradasi fuchsia.
class AppTheme {
  static const Color seed = Color(0xFF7C3AED);
  static const Color lavenderBackground = Color(0xFFF3EDFF);
  static const Color darkBackground = Color(0xFF140E26);

  /// Warna gradasi utama (hero, tombol, tile).
  static const Color violetDeep = Color(0xFF4C1D95);
  static const Color violet = Color(0xFF7C3AED);
  static const Color fuchsia = Color(0xFFC026D3);
  static const Color pink = Color(0xFFEC4899);

  /// Gradasi utama aplikasi.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violetDeep, violet, fuchsia],
  );

  /// Gradasi lembut untuk tile/aksen dari satu warna dasar.
  static LinearGradient tileGradient(Color base) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [base, Color.lerp(base, Colors.white, 0.28)!],
  );

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    ).copyWith(primary: isDark ? const Color(0xFFB794F6) : violet);
    final bg = isDark ? darkBackground : lavenderBackground;
    final barColor = isDark ? const Color(0xFF2B1B52) : const Color(0xFF5B21B6);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: barColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Color(0xB3FFFFFF),
        indicatorColor: Colors.white,
        dividerColor: Colors.transparent,
        labelStyle: TextStyle(fontWeight: FontWeight.w700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF1E1438) : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: alpha(violet, isDark ? 0.35 : 0.16),
        height: 68,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF8B5CF6) : violet,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: alpha(violet, isDark ? 0.4 : 0.18),
        side: BorderSide(color: alpha(violet, 0.25)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: violetDeep,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fuchsia,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  /// Warna permukaan kartu (putih / ungu gelap).
  static Color cardColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF221840)
      : Colors.white;

  /// Dekorasi seragam untuk semua input form.
  static InputDecoration fieldDecoration(
    BuildContext context, {
    required String label,
    String? hint,
    IconData? icon,
    String? helper,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: alpha(violet, 0.25)),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: icon == null ? null : Icon(icon, color: scheme.primary),
      filled: true,
      fillColor: cardColor(context),
      border: outline,
      enabledBorder: outline,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.8),
      ),
    );
  }
}
