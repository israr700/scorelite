import 'package:flutter/material.dart';

class ScoreLiteColors {
  static const Color background = Color(0xFF08130F);
  static const Color card = Color(0xFF10201A);
  static const Color border = Color(0xFF23352C);
  static const Color text = Color(0xFFF2F5F0);
  static const Color accent = Color(0xFFFFB020);
  static const Color wicketRed = Color(0xFFFF5A4E);
  static const Color green = Color(0xFF2B7A4B);
  static const Color field = Color(0xFF08130F);
  static const Color fieldBorder = Color(0xFF1C2B23);
}

final ThemeData darkTheme = ThemeData(
  backgroundColor: ScoreLiteColors.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: ScoreLiteColors.accent,
    brightness: Brightness.dark,
  ),
  scaffoldBackgroundColor: ScoreLiteColors.background,
  appBarTheme: AppBarTheme(
    backgroundColor: ScoreLiteColors.background,
    foregroundColor: ScoreLiteColors.text,
    elevation: 0,
  ),
  cardTheme: CardTheme(
    color: ScoreLiteColors.card,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
  ),
  textTheme: TextTheme(
    headline6: TextStyle(color: ScoreLiteColors.text, fontSize: 28, fontWeight: FontWeight.bold),
    titleLarge: TextStyle(color: ScoreLiteColors.text, fontSize: 22, fontWeight: FontWeight.bold),
    subtitle1: TextStyle(color: ScoreLiteColors.text, fontSize: 16),
    bodyText1: TextStyle(color: ScoreLiteColors.text, fontSize: 16),
    button: TextStyle(color: ScoreLiteColors.accent, fontSize: 16, fontWeight: FontWeight.bold),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: ScoreLiteColors.accent,
      foregroundColor: ScoreLiteColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: ScoreLiteColors.border),
      foregroundColor: ScoreLiteColors.text,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: ScoreLiteColors.green,
      foregroundColor: ScoreLiteColors.text,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    ),
  ),
);
