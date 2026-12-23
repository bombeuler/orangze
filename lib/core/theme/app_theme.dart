import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ThemePalette {
  final String nameEn;
  final String nameZh;
  final Color seedColor;
  final Color lightSurface;
  final Color lightBackground;
  final Color darkSurface;
  final Color darkBackground;

  const ThemePalette({
    required this.nameEn,
    required this.nameZh,
    required this.seedColor,
    required this.lightSurface,
    required this.lightBackground,
    required this.darkSurface,
    required this.darkBackground,
  });

  String nameFor(Locale locale) =>
      locale.languageCode == 'zh' ? nameZh : nameEn;
}

class AppTheme {
  // Keep existing entries in order: themeColorIndex is persisted in backups.
  static const List<ThemePalette> palettes = [
    ThemePalette(
      nameEn: 'Sea Salt',
      nameZh: '海盐薄荷',
      seedColor: Color(0xFF2C8C83),
      lightSurface: Color(0xFFFBFDFC),
      lightBackground: Color(0xFFF0F8F5),
      darkSurface: Color(0xFF15221F),
      darkBackground: Color(0xFF0E1715),
    ),
    ThemePalette(
      nameEn: 'Sky',
      nameZh: '晴空蓝',
      seedColor: Color(0xFF3779C9),
      lightSurface: Color(0xFFFBFCFF),
      lightBackground: Color(0xFFF1F6FF),
      darkSurface: Color(0xFF161E2A),
      darkBackground: Color(0xFF0E1520),
    ),
    ThemePalette(
      nameEn: 'Lavender',
      nameZh: '薰衣草',
      seedColor: Color(0xFF8067C8),
      lightSurface: Color(0xFFFFFBFF),
      lightBackground: Color(0xFFF6F3FF),
      darkSurface: Color(0xFF201C2B),
      darkBackground: Color(0xFF15111E),
    ),
    ThemePalette(
      nameEn: 'Sprout',
      nameZh: '嫩叶绿',
      seedColor: Color(0xFF4E9A63),
      lightSurface: Color(0xFFFBFDF9),
      lightBackground: Color(0xFFF2F8EE),
      darkSurface: Color(0xFF18231A),
      darkBackground: Color(0xFF101811),
    ),
    ThemePalette(
      nameEn: 'Coral',
      nameZh: '珊瑚粉',
      seedColor: Color(0xFFD9677D),
      lightSurface: Color(0xFFFFFBFC),
      lightBackground: Color(0xFFFFF2F4),
      darkSurface: Color(0xFF2A181D),
      darkBackground: Color(0xFF1D1014),
    ),
    ThemePalette(
      nameEn: 'Peach',
      nameZh: '蜜桃橙',
      seedColor: Color(0xFFE4874E),
      lightSurface: Color(0xFFFFFCF9),
      lightBackground: Color(0xFFFFF4EA),
      darkSurface: Color(0xFF2A1C15),
      darkBackground: Color(0xFF1E120C),
    ),
    ThemePalette(
      nameEn: 'Periwinkle',
      nameZh: '长春花蓝',
      seedColor: Color(0xFF5E72CC),
      lightSurface: Color(0xFFFBFBFF),
      lightBackground: Color(0xFFF2F4FF),
      darkSurface: Color(0xFF1A1D2B),
      darkBackground: Color(0xFF111421),
    ),
    ThemePalette(
      nameEn: 'Honey',
      nameZh: '蜂蜜金',
      seedColor: Color(0xFFB98125),
      lightSurface: Color(0xFFFFFCF7),
      lightBackground: Color(0xFFFFF7E8),
      darkSurface: Color(0xFF292116),
      darkBackground: Color(0xFF1B160D),
    ),
    ThemePalette(
      nameEn: 'Berry Bloom',
      nameZh: '樱花莓',
      seedColor: Color(0xFFB75B96),
      lightSurface: Color(0xFFFFFAFD),
      lightBackground: Color(0xFFFFF1F8),
      darkSurface: Color(0xFF281720),
      darkBackground: Color(0xFF1A0F15),
    ),
  ];

  static ThemePalette paletteFor(int index) =>
      palettes[index.clamp(0, palettes.length - 1)];

  static Color seedColor(int index) => paletteFor(index).seedColor;

  static ThemeData light([int index = 0]) {
    final palette = paletteFor(index);
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.seedColor,
      brightness: Brightness.light,
      surface: palette.lightSurface,
    );
    return _theme(scheme, palette.lightBackground);
  }

  static ThemeData dark([int index = 0]) {
    final palette = paletteFor(index);
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.seedColor,
      brightness: Brightness.dark,
      surface: palette.darkSurface,
    );
    return _theme(scheme, palette.darkBackground);
  }

  static SystemUiOverlayStyle overlayStyleFor(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: scheme.surface,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static ThemeData _theme(ColorScheme scheme, Color background) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4),
      bodySmall: TextStyle(fontSize: 12, height: 1.35),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: overlayStyleFor(scheme),
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _inputBorder(scheme.outlineVariant),
      enabledBorder: _inputBorder(scheme.outlineVariant),
      focusedBorder: _inputBorder(scheme.primary, width: 1.5),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
  );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
}
