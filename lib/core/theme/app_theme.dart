import 'package:flutter/material.dart';

class AppTheme {
  /// 🎨 Couleur principale (bleu indigo pro)
  static const Color _primaryColor = Color(0xFF3B5BDB);

  /// ─────────────────────────────────────────────
  /// ☀️ LIGHT THEME
  /// ─────────────────────────────────────────────

  static final ThemeData light = ThemeData(
    useMaterial3: true,

    colorScheme: ColorScheme.fromSeed(
      seedColor: _primaryColor,
      brightness: Brightness.light,
    ),

    fontFamily: 'Roboto',

    /// 🧭 AppBar
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),

    /// 🧩 Cards
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
    ),

    /// ✍️ Inputs
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );

  /// ─────────────────────────────────────────────
  /// 🌙 DARK THEME
  /// ─────────────────────────────────────────────

  static final ThemeData dark = ThemeData(
    useMaterial3: true,

    colorScheme: ColorScheme.fromSeed(
      seedColor: _primaryColor,
      brightness: Brightness.dark,
    ),
  );
}