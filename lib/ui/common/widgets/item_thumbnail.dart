import 'dart:io';

import 'package:flutter/material.dart';

class ItemThumbnail extends StatelessWidget {
  const ItemThumbnail({
    super.key,
    this.imagePath,
    this.imageProvider,
    this.size = 48,
  });

  final String? imagePath;
  final ImageProvider<Object>? imageProvider;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasImage =
        imageProvider != null ||
        (imagePath != null && File(imagePath!).existsSync());
    return ClipRRect(
      borderRadius: BorderRadius.circular(size >= 96 ? 10 : 6),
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

  Widget _fallback(ColorScheme colors) => ColoredBox(
    color: colors.primaryContainer,
    child: Icon(Icons.inventory_2_outlined, color: colors.primary),
  );
}
