import 'package:flutter/material.dart';

class AppTheme {
  static const background = Color(0xFF08080D);
  static const surface = Color(0xFF12121B);
  static const surface2 = Color(0xFF1A1925);
  static const violet = Color(0xFF9B5CFF);
  static const violetBright = Color(0xFFBB86FF);
  static const muted = Color(0xFF9995A8);

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: violet,
      secondary: violetBright,
      surface: surface,
      error: Color(0xFFFF647C),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardColor: surface,
    dividerColor: Colors.white12,
    useMaterial3: true,
  );
}
