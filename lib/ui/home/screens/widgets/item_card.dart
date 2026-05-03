import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../../../data/repositories/item_image_repository.dart';

class ItemCard extends StatelessWidget {
  final String itemId;
  final String name;
  final int quantity;
  final bool isFrequent;
  final DateTime? expiryDate;
  final List<String>? tagNames;
  final String? locationPath;
  final String? identityName;
  final VoidCallback onTap;

  const ItemCard({
    super.key,
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.isFrequent,
    this.expiryDate,
    this.tagNames,
    this.locationPath,
    this.identityName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final repo = ItemImageRepository();
    final images = repo.getByItemId(itemId);
    final hasPhoto = images.isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo or placeholder
              if (hasPhoto)
                ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AspectRatio(
                      aspectRatio: 1.2,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(File(images.first.filePath), fit: BoxFit.cover),
                          if (images.length > 1)
                            Positioned(
                              top: 6, right: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                    color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                                child: Text('+${images.length - 1}',
                                    style: const TextStyle(color: Colors.white, fontSize: 10)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ]
              else ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: 1.2,
                    child: Container(
                      color: colors.primaryContainer.withAlpha(60),
                      child: Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 32,
                          color: colors.primary.withAlpha(100),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],

              // Identity chip
              if (identityName != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withAlpha(120),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          identityName!,
                          style: TextStyle(fontSize: 9, color: colors.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),

              // Name + badges
              Row(
                children: [
                    Expanded(
                      child: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    if (quantity > 1)
                      Text(' ×$quantity',
                          style: TextStyle(fontSize: 11, color: colors.outline, fontWeight: FontWeight.w500)),
                    if (isFrequent) ...[
                      const SizedBox(width: 3),
                      Icon(Icons.star_rounded, size: 14, color: colors.tertiary),
                    ],
                    if (expiryDate != null) ...[
                      const SizedBox(width: 3),
                      Icon(
                        expiryDate!.isBefore(DateTime.now()) ? Icons.error_outline : Icons.schedule,
                        size: 14,
                        color: expiryDate!.isBefore(DateTime.now()) ? colors.error : colors.tertiary,
                      ),
                    ],
                  ],
              ),

              if (tagNames != null && tagNames!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 3, runSpacing: 2,
                  children: tagNames!.take(3).map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                            color: colors.primaryContainer.withAlpha(80),
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(t,
                            style: TextStyle(fontSize: 9, color: colors.onPrimaryContainer)),
                      )).toList(),
                ),
              ],

              if (locationPath != null && locationPath!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 11, color: colors.outline.withAlpha(150)),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(locationPath!,
                          style: TextStyle(fontSize: 10, color: colors.outline, height: 1.2),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
