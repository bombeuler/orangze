import 'package:flutter/material.dart';
import '../../../../../../data/models/item_image.dart';
import '../../../../../../data/repositories/item_image_repository.dart';
import '../../../../../../l10n/l10n.dart';
import '../../../common/widgets/item_thumbnail.dart';

class ItemCard extends StatelessWidget {
  final String itemId;
  final String name;
  final int quantity;
  final bool isFrequent;
  final DateTime? expiryDate;
  final String? locationPath;
  final String? categoryLabel;
  final List<ItemImage>? images;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final ValueChanged<bool?>? onSelectionChanged;
  final bool selected;
  final bool selectionMode;

  const ItemCard({
    super.key,
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.isFrequent,
    this.expiryDate,
    this.locationPath,
    this.categoryLabel,
    this.images,
    required this.onTap,
    this.onLongPress,
    this.onSelectionChanged,
    this.selected = false,
    this.selectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final resolvedImages = images ?? ItemImageRepository().getByItemId(itemId);
    final hasPhoto = resolvedImages.isNotEmpty;
    final isOutOfStock = quantity <= 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: selectionMode
            ? () => onSelectionChanged?.call(!selected)
            : onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Opacity(
                opacity: isOutOfStock ? 0.6 : 1,
                child: Stack(
                  children: [
                    ItemThumbnail(
                      imagePath: hasPhoto ? resolvedImages.first.filePath : null,
                      size: 64,
                      label: name,
                      colorSeed: categoryLabel ?? name,
                    ),
                    if (resolvedImages.length > 1)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: _PhotoCount(count: resolvedImages.length),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: isOutOfStock
                                      ? colors.onSurfaceVariant
                                      : null,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _QuantityBadge(
                          quantity: quantity,
                          outOfStockLabel: l10n.outOfStock,
                        ),
                      ],
                    ),
                    if (locationPath != null && locationPath!.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        locationPath!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (categoryLabel != null && categoryLabel!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        categoryLabel!,
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: colors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (isFrequent || expiryDate != null) ...[
                      const SizedBox(height: 6),
                      Icon(
                        expiryDate?.isBefore(DateTime.now()) == true
                            ? Icons.error_outline
                            : isFrequent
                            ? Icons.star_rounded
                            : Icons.schedule,
                        size: 16,
                        color: expiryDate?.isBefore(DateTime.now()) == true
                            ? colors.error
                            : colors.tertiary,
                      ),
                    ],
                  ],
                ),
              ),
              if (selectionMode)
                Checkbox(value: selected, onChanged: onSelectionChanged)
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoCount extends StatelessWidget {
  final int count;
  const _PhotoCount({required this.count});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      '+${count - 1}',
      style: const TextStyle(color: Colors.white, fontSize: 10),
    ),
  );
}

class _QuantityBadge extends StatelessWidget {
  final int quantity;
  final String outOfStockLabel;
  const _QuantityBadge({required this.quantity, required this.outOfStockLabel});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isOutOfStock = quantity <= 0;
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isOutOfStock
            ? colors.errorContainer
            : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isOutOfStock ? outOfStockLabel : '×$quantity',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: isOutOfStock ? colors.onErrorContainer : null,
          fontWeight: isOutOfStock ? FontWeight.w600 : null,
        ),
      ),
    );
  }
}
