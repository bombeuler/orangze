import 'package:flutter/material.dart';

class IconPicker extends StatelessWidget {
  final int? selectedIcon;
  final ValueChanged<int> onIconSelected;

  const IconPicker({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
  });

  static const icons = [
    Icons.home,
    Icons.apartment,
    Icons.business,
    Icons.store,
    Icons.warehouse,
    Icons.garage,
    Icons.kitchen,
    Icons.bed,
    Icons.chair,
    Icons.weekend,
    Icons.checkroom,
    Icons.inventory_2,
    Icons.medication,
    Icons.book,
    Icons.toys,
    Icons.sports_esports,
    Icons.build,
    Icons.electrical_services,
    Icons.computer,
    Icons.phone_android,
  ];

  static IconData iconForCodePoint(int codePoint) {
    return icons.where((icon) => icon.codePoint == codePoint).firstOrNull ??
        Icons.home;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: icons.map((icon) {
        final isSelected = selectedIcon == icon.codePoint;
        return GestureDetector(
          onTap: () => onIconSelected(icon.codePoint),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        );
      }).toList(),
    );
  }
}
