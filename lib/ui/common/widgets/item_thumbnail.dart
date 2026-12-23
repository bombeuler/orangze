import 'dart:io';

import 'package:flutter/material.dart';

class ItemThumbnail extends StatelessWidget {
  const ItemThumbnail({
    super.key,
    this.imagePath,
    this.imageProvider,
    this.size = 48,
    this.label,
    this.colorSeed,
  });

  final String? imagePath;
  final ImageProvider<Object>? imageProvider;
  final double size;
  final String? label;
  final String? colorSeed;

  static const _seedColors = <Color>[
    Color(0xFF2C8C83),
    Color(0xFF3779C9),
    Color(0xFF8067C8),
    Color(0xFF4E9A63),
    Color(0xFFD9677D),
    Color(0xFFE4874E),
    Color(0xFF5E72CC),
    Color(0xFFB98125),
    Color(0xFFB75B96),
    Color(0xFF2B8A9E),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasImage =
        imageProvider != null ||
        (imagePath != null && File(imagePath!).existsSync());
    return ClipRRect(
      borderRadius: BorderRadius.circular(size >= 96 ? 12 : 10),
      child: SizedBox(
        width: size,
        height: size,
        child: hasImage
            ? imageProvider == null
                  ? Image.file(
                      File(imagePath!),
                      fit: BoxFit.cover,
                      cacheWidth:
                          (size * MediaQuery.devicePixelRatioOf(context))
                              .round(),
                      errorBuilder: (_, _, _) => _fallback(colors),
                    )
                  : Image(
                      image: imageProvider!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _fallback(colors),
                    )
            : _fallback(colors),
      ),
    );
  }

  Widget _fallback(ColorScheme colors) {
    final trimmed = label?.trim() ?? '';
    if (trimmed.isEmpty) {
      return ColoredBox(
        color: colors.primaryContainer,
        child: Icon(Icons.inventory_2_outlined, color: colors.primary),
      );
    }
    final glyph = trimmed.characters.first.toUpperCase();
    final (bg, fg) = _monogramColors(
      colorSeed?.trim().isNotEmpty == true ? colorSeed!.trim() : trimmed,
      colors.brightness,
    );
    return ColoredBox(
      color: bg,
      child: Center(
        child: Text(
          glyph,
          style: TextStyle(
            color: fg,
            fontSize: (size * 0.42).clamp(16.0, 42.0),
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }

  static (Color, Color) _monogramColors(String seed, Brightness brightness) {
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    final base = _seedColors[hash % _seedColors.length];
    if (brightness == Brightness.dark) {
      return (
        Color.lerp(base, Colors.black, 0.58)!,
        Color.lerp(base, Colors.white, 0.72)!,
      );
    }
    return (
      Color.lerp(base, Colors.white, 0.84)!,
      Color.lerp(base, Colors.black, 0.16)!,
    );
  }
}
