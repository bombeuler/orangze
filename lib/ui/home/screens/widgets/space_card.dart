import 'dart:io';
import 'package:flutter/material.dart';

import '../../../../../data/models/space.dart';
import '../../../common/widgets/icon_picker.dart';
import '../../../../l10n/l10n.dart';

class SpaceCard extends StatelessWidget {
  final Space space;
  final int itemCount;
  final int locationCount;
  final VoidCallback onTap;
  final VoidCallback? onMore;

  const SpaceCard({
    super.key,
    required this.space,
    required this.itemCount,
    required this.locationCount,
    required this.onTap,
    this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = Color(space.color);
    final hasPhoto = space.photoPath != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: hasPhoto
                      ? Image.file(File(space.photoPath!), fit: BoxFit.cover)
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                color.withAlpha(60),
                                color.withAlpha(15),
                              ],
                            ),
                          ),
                          child: Icon(
                            IconPicker.iconForCodePoint(space.icon),
                            color: color.withAlpha(170),
                            size: 32,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      space.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      AppLocalizations.of(
                        context,
                      ).spaceSummary(locationCount, itemCount),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onMore != null)
                IconButton(
                  tooltip: AppLocalizations.of(context).moreOptions,
                  onPressed: onMore,
                  icon: const Icon(Icons.more_horiz),
                )
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
