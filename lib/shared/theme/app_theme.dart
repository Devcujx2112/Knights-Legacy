import 'package:flutter/material.dart';

class AppTheme {
  static const gold = Color(0xFFFFC94D);
  static const bg = Color(0xFF14101F);
  static const panel = Color(0xFF241B38);

  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: gold, surface: panel),
        useMaterial3: true,
      );
}
