import 'package:flutter/material.dart';

/// Tema eSurat — versi final (campuran v1 + v2), disahkan 5 Des 2026.
/// Token sama persis dengan Design_System_eSurat_Final.md dan Figma final.
class EsuratColors {
  // Terang
  static const primary = Color(0xFF0C5B4C);
  static const primaryDark = Color(0xFF08473B);
  static const primaryContainer = Color(0xFFDCEEE8);
  static const onPrimary = Color(0xFFFFFFFF);
  static const gold = Color(0xFFC9A227);
  static const background = Color(0xFFF7F5F0);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF1EDE3);
  static const border = Color(0xFFE4DFD2);
  static const ink = Color(0xFF1E2421);
  static const textSecondary = Color(0xFF5F6B64);
  static const error = Color(0xFFC81E1E);

  static const statusBaruBg = Color(0xFFE3EDFB);
  static const statusBaruFg = Color(0xFF2456A6);
  static const statusDiprosesBg = Color(0xFFFBF0D9);
  static const statusDiprosesFg = Color(0xFF8A5A00);
  static const statusSelesaiBg = Color(0xFFE2F2E6);
  static const statusSelesaiFg = Color(0xFF1E6B3A);

  static const sifatSegeraBg = Color(0xFFFDE7E7);
  static const sifatSegeraFg = Color(0xFFB42318);
  static const sifatPentingBg = Color(0xFFFDF0DC);
  static const sifatPentingFg = Color(0xFF9A6200);
  static const sifatBiasaBg = Color(0xFFECEDEA);
  static const sifatBiasaFg = Color(0xFF4E5A54);

  static const prioSegera = Color(0xFFC81E1E);
  static const prioPenting = Color(0xFFD97D06);
  static const prioBiasa = Color(0xFF9AA8A0);

  // Gelap
  static const darkPrimary = Color(0xFF5FC9AE);
  static const darkPrimaryContainer = Color(0xFF123B32);
  static const darkOnPrimary = Color(0xFF06231C);
  static const darkGold = Color(0xFFE3C04A);
  static const darkBackground = Color(0xFF111613);
  static const darkSurface = Color(0xFF1B211D);
  static const darkSurfaceMuted = Color(0xFF232B26);
  static const darkBorder = Color(0xFF2E3833);
  static const darkInk = Color(0xFFEDEBE4);
  static const darkTextSecondary = Color(0xFFA9B3AC);
  static const darkError = Color(0xFFF28B82);
}

/// Warna avatar inisial per instansi pengirim.
const Map<String, Color> kAvatarColors = {
  'Diskominfo': Color(0xFF0C5B4C),
  'Sekretariat Daerah': Color(0xFF0E7490),
  'Dinas Kesehatan': Color(0xFF15803D),
  'Inspektorat': Color(0xFF7C3AED),
  'Bappeda': Color(0xFFB45309),
  'Dinas Perhubungan': Color(0xFF0369A1),
};

TextTheme _textTheme(Color ink, Color secondary) {
  const family = 'Plus Jakarta Sans';
  return TextTheme(
    displaySmall: TextStyle(fontFamily: family, fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w800, color: ink),
    headlineMedium: TextStyle(fontFamily: family, fontSize: 26, height: 34 / 26, fontWeight: FontWeight.w800, color: ink),
    titleLarge: TextStyle(fontFamily: family, fontSize: 21, height: 28 / 21, fontWeight: FontWeight.w700, color: ink),
    titleMedium: TextStyle(fontFamily: family, fontSize: 16, height: 23 / 16, fontWeight: FontWeight.w600, color: ink),
    bodyLarge: TextStyle(fontFamily: family, fontSize: 16, height: 24 / 16, color: ink),
    bodyMedium: TextStyle(fontFamily: family, fontSize: 14, height: 21 / 14, color: ink),
    bodySmall: TextStyle(fontFamily: family, fontSize: 12, height: 17 / 12, color: secondary),
    labelLarge: TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600, color: ink),
    labelSmall: TextStyle(fontFamily: family, fontSize: 11, height: 15 / 11, fontWeight: FontWeight.w600, color: ink),
  );
}

/// Gaya khusus: kop surat (serif) dan nomor surat (mono).
const TextStyle kKopStyle = TextStyle(
  fontFamily: 'Source Serif 4',
  fontSize: 18,
  height: 24 / 18,
  fontWeight: FontWeight.w600,
);
const TextStyle kNomorStyle = TextStyle(
  fontFamily: 'IBM Plex Mono',
  fontSize: 12,
  height: 16 / 12,
);

ThemeData esuratLightTheme() {
  final scheme = ColorScheme(
    brightness: Brightness.light,
    primary: EsuratColors.primary,
    onPrimary: EsuratColors.onPrimary,
    primaryContainer: EsuratColors.primaryContainer,
    onPrimaryContainer: EsuratColors.primaryDark,
    secondary: EsuratColors.gold,
    onSecondary: EsuratColors.ink,
    error: EsuratColors.error,
    onError: Colors.white,
    surface: EsuratColors.surface,
    onSurface: EsuratColors.ink,
    onSurfaceVariant: EsuratColors.textSecondary,
    outline: EsuratColors.border,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EsuratColors.background,
    fontFamily: 'Plus Jakarta Sans',
    textTheme: _textTheme(EsuratColors.ink, EsuratColors.textSecondary),
    appBarTheme: const AppBarTheme(
      backgroundColor: EsuratColors.background,
      foregroundColor: EsuratColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: EsuratColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: EsuratColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: EsuratColors.primary,
        foregroundColor: EsuratColors.onPrimary,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: EsuratColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EsuratColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EsuratColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EsuratColors.primary, width: 1.5),
      ),
    ),
  );
}

ThemeData esuratDarkTheme() {
  final scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: EsuratColors.darkPrimary,
    onPrimary: EsuratColors.darkOnPrimary,
    primaryContainer: EsuratColors.darkPrimaryContainer,
    onPrimaryContainer: EsuratColors.darkPrimary,
    secondary: EsuratColors.darkGold,
    onSecondary: EsuratColors.darkOnPrimary,
    error: EsuratColors.darkError,
    onError: EsuratColors.darkOnPrimary,
    surface: EsuratColors.darkSurface,
    onSurface: EsuratColors.darkInk,
    onSurfaceVariant: EsuratColors.darkTextSecondary,
    outline: EsuratColors.darkBorder,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EsuratColors.darkBackground,
    fontFamily: 'Plus Jakarta Sans',
    textTheme: _textTheme(EsuratColors.darkInk, EsuratColors.darkTextSecondary),
    appBarTheme: const AppBarTheme(
      backgroundColor: EsuratColors.darkBackground,
      foregroundColor: EsuratColors.darkInk,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: EsuratColors.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: EsuratColors.darkBorder),
      ),
    ),
  );
}
