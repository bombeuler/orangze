import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orangze/core/theme/app_theme.dart';

void main() {
  test('fresh palettes preserve the persisted index order', () {
    expect(AppTheme.palettes, hasLength(9));
    expect(AppTheme.palettes[0].nameEn, 'Sea Salt');
    expect(AppTheme.palettes[7].nameEn, 'Honey');
    expect(AppTheme.palettes[8].nameEn, 'Berry Bloom');
    expect(AppTheme.palettes[8].nameZh, '樱花莓');
  });

  test('Berry Bloom supplies authored light and dark surfaces', () {
    final palette = AppTheme.palettes[8];

    expect(AppTheme.light(8).scaffoldBackgroundColor, palette.lightBackground);
    expect(AppTheme.dark(8).scaffoldBackgroundColor, palette.darkBackground);
    expect(AppTheme.seedColor(8), const Color(0xFFB75B96));
  });

  test('sets contrasting status bar icon brightness for light and dark themes', () {
    expect(
      AppTheme.light().appBarTheme.systemOverlayStyle?.statusBarIconBrightness,
      Brightness.dark,
    );
    expect(
      AppTheme.dark().appBarTheme.systemOverlayStyle?.statusBarIconBrightness,
      Brightness.light,
    );
  });
}
