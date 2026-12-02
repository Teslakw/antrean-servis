import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palet glass clean: latar abu rata, kartu putih, aksen merah.
/// Perubahan warna wajib memperbarui docs/DESIGN.md dan mengecek kontras ulang.
const Color canvas = Color(0xFFF4F5F7);
const Color paper = canvas;
const Color ink = Color(0xFF111318);
const Color primary = Color(0xFF111318);
const Color accentSoft = Color(0xFFF1F2F4);
const Color muted = Color(0xFF666C75);
const Color outline = Color(0xFFE6E7EB);
const Color surface = Color(0xFFFFFFFF);
const Color surfaceSubtle = Color(0xFFF7F7F9);

/// Kaca terang: gradien putih ke abu sangat muda, dengan blur.
const List<Color> navGradient = [Color(0x99FFFFFF), Color(0x66E9EBF0)];
const Color dockBorder = Color(0xD9FFFFFF);

const List<BoxShadow> cardShadows = [
  BoxShadow(
    color: Color(0x14101828),
    blurRadius: 24,
    offset: Offset(0, 10),
  ),
  BoxShadow(
    color: Color(0x08000000),
    blurRadius: 4,
    offset: Offset(0, 2),
  ),
];

const List<BoxShadow> dockShadows = [
  BoxShadow(
    color: Color(0x33101828),
    blurRadius: 30,
    offset: Offset(0, 14),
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

  final textTheme = base.textTheme.copyWith(
    displaySmall: const TextStyle(
      color: ink,
      fontSize: 30,
      height: 1.06,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
    ),
    headlineSmall: const TextStyle(
      color: ink,
      fontSize: 22,
      height: 1.15,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
    ),
    titleLarge: const TextStyle(
      color: ink,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleMedium: const TextStyle(
      color: ink,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
    bodyMedium: const TextStyle(
      color: muted,
      fontSize: 14,
      height: 1.45,
    ),
    bodySmall: const TextStyle(
      color: muted,
      fontSize: 12,
      height: 1.4,
    ),
    labelLarge: const TextStyle(
      color: ink,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  );

  return base.copyWith(
    textTheme: textTheme,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    scaffoldBackgroundColor: canvas,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: ink,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: surface,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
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
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primary, width: 1.6),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: surface,
      selectedColor: ink,
      labelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      secondaryLabelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      shape: const StadiumBorder(),
      side: const BorderSide(color: outline),
    ),
    dividerTheme: const DividerThemeData(color: outline, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
