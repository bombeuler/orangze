import 'dart:io';
import 'package:flutter/material.dart';

import '../../../../../data/models/space.dart';

class SpaceCard extends StatelessWidget {
  final Space space;
  final int itemCount;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const SpaceCard({
    super.key,
    required this.space,
    required this.itemCount,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(space.color);
    final hasPhoto = space.photoPath != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withAlpha(80)),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 132,
              child: hasPhoto
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(space.photoPath!), fit: BoxFit.cover),
                        Positioned(
                          bottom: 0, left: 0, right: 0, height: 40,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withAlpha(120)],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: color.withAlpha(30),
                      child: Center(
                        child: Icon(
                          IconData(space.icon, fontFamily: 'MaterialIcons'),
                          color: color,
                          size: 40,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    space.name,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$itemCount items',
                    style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
