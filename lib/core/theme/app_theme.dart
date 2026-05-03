import 'package:flutter/material.dart';

class AppTheme {
  static const List<({String label, Color color})> palettes = [
    (label: '青色', color: Colors.teal),
    (label: '蓝色', color: Colors.blue),
    (label: '紫色', color: Colors.deepPurple),
    (label: '绿色', color: Colors.green),
    (label: '粉色', color: Colors.pink),
    (label: '橙色', color: Colors.orange),
    (label: '靛蓝', color: Colors.indigo),
    (label: '棕色', color: Colors.brown),
  ];

  static Color seedColor(int index) => palettes[index.clamp(0, palettes.length - 1)].color;

  static ThemeData light({Color seedColor = Colors.teal}) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData dark({Color seedColor = Colors.teal}) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
