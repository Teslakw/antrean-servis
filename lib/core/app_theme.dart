import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palet utama gaya glassmorphism modern (lihat docs/DESIGN.md).
/// Perubahan warna wajib memperbarui dokumen itu dan mengecek kontras ulang.
const Color canvas = Color(0xFFF4F5F7);
const Color paper = canvas;
const Color ink = Color(0xFF18181B);
const Color primary = Color(0xFFD12A1F);
const Color accentSoft = Color(0xFFFEF2F2);
const Color muted = Color(0xFF52525B);
const Color outline = Color(0xFFE4E4E7);
const Color surface = Color(0xFFFFFFFF);
const Color surfaceSubtle = Color(0xFFF8F9FB);

const Color darkGlass = Color(0x7818181B);
const Color darkGlassTop = Color(0x5218181B);
const Color darkGlassBorder = Color(0x80FFFFFF);
const Color lightGlass = Color(0x8CFFFFFF);
const Color lightGlassBorder = Color(0xD9FFFFFF);

const List<BoxShadow> cardShadows = [
  BoxShadow(
    color: Color(0x0F18181B),
    blurRadius: 20,
    offset: Offset(0, 8),
  ),
];

const List<BoxShadow> glassShadows = [
  BoxShadow(
    color: Color(0x1F18181B),
    blurRadius: 24,
    offset: Offset(0, 10),
  ),
];

/// Arah visual ada di docs/DESIGN.md.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: primary,
    onPrimary: Colors.white,
    surface: surface,
    onSurface: ink,
    outline: outline,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme);

  return base.copyWith(
    scaffoldBackgroundColor: canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: ink,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: outline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        side: const BorderSide(color: outline),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(48, 48),
        shape: const StadiumBorder(),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: surface,
      selectedColor: ink,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      shape: const StadiumBorder(),
      side: const BorderSide(color: outline),
    ),
    dividerTheme: const DividerThemeData(color: outline, thickness: 1),
  );
}
