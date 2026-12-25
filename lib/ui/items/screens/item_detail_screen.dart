import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:saver_gallery/saver_gallery.dart';

import '../../../core/utils/storage_paths.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/reminder/reminder_bloc.dart';
import '../../../bloc/reminder/reminder_event.dart';
import '../../../bloc/reminder/reminder_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_state.dart';
import '../../../../data/models/item.dart';
import '../../../../data/models/item_image.dart';
import '../../../../data/models/category.dart';
import '../../../../data/models/location.dart';
import '../../../../data/models/space.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/sort_utils.dart';
import '../../../../l10n/l10n.dart';
import '../../../../data/repositories/daily_suite_plan_repository.dart';
import '../../../../data/repositories/item_image_repository.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/item_thumbnail.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';
import '../../common/widgets/tag_chip.dart';

class ItemDetailScreen extends StatelessWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ItemBloc, ItemState>(
      buildWhen: (_, state) => state is ItemsLoaded,
      builder: (context, state) {
        if (state is ItemsLoaded) {
          final item = state.items.where((i) => i.id == itemId).firstOrNull;

          if (item == null) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(child: Text(l10n.itemNotFound)),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(item.name),
              actions: [
                IconButton(
                  tooltip: l10n.editItem,
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.push('/items/$itemId/edit'),
                ),
                PopupMenuButton<String>(
                  key: const ValueKey('item_detail_more_menu'),
                  tooltip: l10n.moreOptions,
                  onSelected: (value) async {
                    switch (value) {
                      case 'duplicate':
                        _duplicateItem(context, item);
                      case 'today_bag':
                        _addToTodayBag(context, item);
                      case 'move':
                        await _showMoveSheet(context, item);
                      case 'remind':
                        await _showAddReminderDialog(context, item);
                      case 'delete':
                        await _confirmDelete(context, item);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'duplicate',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.copy_outlined, size: 20),
                        title: Text(l10n.duplicateItem),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'today_bag',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.work_outline_rounded,
                          size: 20,
                        ),
                        title: Text(l10n.addToTodayBag),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'move',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.drive_file_move_outline,
                          size: 20,
                        ),
                        title: Text(l10n.moveItem),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remind',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.notifications_active_outlined,
                          size: 20,
                        ),
                        title: Text(l10n.setReminder),
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        title: Text(
                          l10n.deleteItem,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: context.useSplitLayout
                ? CenteredContentContainer(
                    maxWidth: 1120,
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          key: const ValueKey('item_detail_desktop_media_pane'),
                          width: 380,
                          child: _DesktopItemPhotoPane(
                            itemId: item.id,
                            itemName: item.name,
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          key: const ValueKey('item_detail_desktop_info_pane'),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.only(bottom: 32),
                            child: _buildDetailSections(context, item, l10n),
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ItemPhotoGallery(
                          itemId: item.id,
                          itemName: item.name,
                        ),
                        const SizedBox(height: 20),
                        _buildDetailSections(context, item, l10n),
                      ],
                    ),
                  ),
          );
        }

        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildDetailSections(
    BuildContext context,
    Item item,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuantityStepper(
                        quantity: item.quantity,
                        outOfStockLabel: l10n.outOfStock,
                        decreaseTooltip: l10n.decreaseQuantity,
                        increaseTooltip: l10n.increaseQuantity,
                        onDecrement: item.quantity <= 0
                            ? null
                            : () => _adjustQuantity(context, item, -1),
                        onIncrement: () => _adjustQuantity(context, item, 1),
                      ),
                    ],
                  ),
                  if (item.isFrequent) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: Theme.of(context).colorScheme.tertiary,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.isFrequent,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        key: const ValueKey('item_detail_move_button'),
                        avatar: const Icon(
                          Icons.drive_file_move_outline,
                          size: 18,
                        ),
                        label: Text(l10n.moveItem),
                        onPressed: () => _showMoveSheet(context, item),
                      ),
                      ActionChip(
                        key: const ValueKey('item_detail_remind_button'),
                        avatar: const Icon(
                          Icons.notifications_active_outlined,
                          size: 18,
                        ),
                        label: Text(l10n.setReminder),
                        onPressed: () => _showAddReminderDialog(context, item),
                      ),
                      ActionChip(
                        key: const ValueKey('item_detail_add_today_bag_button'),
                        avatar: const Icon(
                          Icons.work_outline_rounded,
                          size: 18,
                        ),
                        label: Text(l10n.addToTodayBag),
                        onPressed: () => _addToTodayBag(context, item),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.locationPath,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _showMoveSheet(context, item),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: _LocationPathBuilder(
                          locationId: item.locationId,
                          moveLabel: l10n.move,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.itemDetail,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Identity
                          if (item.identity != null) ...[
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item.identity!,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],

                          // Category
                          if (item.categoryId != null)
                            BlocBuilder<CategoryBloc, CategoryState>(
                              builder: (context, catState) {
                                if (catState is CategoriesLoaded) {
                                  final path = _buildCatPath(
                                    catState.categories,
                                    item.categoryId!,
                                  );
                                  return Column(
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.category_outlined,
                                            size: 18,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            path,
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.outline,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),

                          // Tags
                          BlocBuilder<TagBloc, TagState>(
                            builder: (context, tagState) {
                              if (tagState is TagsLoaded &&
                                  item.tags.isNotEmpty) {
                                final itemTags = tagState.tags
                                    .where((t) => item.tags.contains(t.id))
                                    .toList();
                                if (itemTags.isNotEmpty) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.tags,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        children: itemTags
                                            .map(
                                              (t) => SimpleTagChip(
                                                label: t.name,
                                                color: Color(t.color),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                  );
                                }
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Note
                  if (item.note != null && item.note!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.note,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(item.note!),
                        ),
                      ),
                    ),
                  ],

                  // Expiry date
                  if (item.expiryDate != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.expiryDate,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              item.expiryDate!.isBefore(DateTime.now())
                                  ? Icons.warning_amber
                                  : Icons.event,
                              size: 18,
                              color: item.expiryDate!.isBefore(DateTime.now())
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.tertiary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              item.expiryDate!.toDisplayDate(
                                Localizations.localeOf(context).languageCode,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Suites
                  BlocBuilder<SuiteBloc, SuiteState>(
                    builder: (context, suiteState) {
                      if (suiteState is SuitesLoaded) {
                        final suites = suiteState.suites
                            .where((s) => s.memberItemIds.contains(item.id))
                            .toList();

                        if (suites.isNotEmpty) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 24),
                              Text(
                                l10n.belongsToSuites,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              Card(
                                child: Column(
                                  children: suites
                                      .map(
                                        (s) => ListTile(
                                          leading: const Icon(
                                            Icons.widgets_outlined,
                                          ),
                                          title: Text(s.name),
                                          trailing: const Icon(
                                            Icons.chevron_right,
                                          ),
                                          onTap: () =>
                                              context.push('/suites/${s.id}'),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ],
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // Linked reminders
                  BlocBuilder<ReminderBloc, ReminderState>(
                    builder: (context, reminderState) {
                      if (reminderState is! RemindersLoaded) {
                        return const SizedBox.shrink();
                      }
                      final linked =
                          reminderState.reminders
                              .where((r) => r.itemId == item.id)
                              .toList()
                            ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
                      if (linked.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            l10n.linkedReminders,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: Column(
                              children: linked
                                  .map(
                                    (reminder) => ListTile(
                                      leading: Icon(
                                        reminder.isCompleted
                                            ? Icons.check_circle_outline
                                            : Icons.notifications_active_outlined,
                                        color: reminder.isCompleted
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.outline
                                            : Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                      ),
                                      title: Text(
                                        reminder.title,
                                        style: reminder.isCompleted
                                            ? const TextStyle(
                                                decoration:
                                                    TextDecoration.lineThrough,
                                              )
                                            : null,
                                      ),
                                      subtitle: Text(
                                        reminder.remindAt
                                            .toIso8601String()
                                            .substring(0, 16)
                                            .replaceFirst('T', ' '),
                                      ),
                                      trailing: reminder.isCompleted
                                          ? null
                                          : IconButton(
                                              icon: const Icon(
                                                Icons.check_rounded,
                                              ),
                                              onPressed: () => context
                                                  .read<ReminderBloc>()
                                                  .add(
                                                    MarkReminderCompleted(
                                                      reminder.id,
                                                    ),
                                                  ),
                                            ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
      ],
    );
  }

  void _adjustQuantity(BuildContext context, Item item, int delta) {
    final next = (item.quantity + delta).clamp(0, 999999);
    if (next == item.quantity) return;
    item.quantity = next;
    context.read<ItemBloc>().add(UpdateItem(item));
  }

  void _duplicateItem(BuildContext context, Item item) {
    final l10n = AppLocalizations.of(context);
    context.read<ItemBloc>().add(
      AddItem(
        name: '${item.name} (${l10n.copySuffix})',
        locationId: item.locationId,
        quantity: item.quantity,
        note: item.note,
        tags: List<String>.from(item.tags),
        expiryDate: item.expiryDate,
        isFrequent: item.isFrequent,
        identity: item.identity,
        categoryId: item.categoryId,
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.itemDuplicated)));
  }

  void _addToTodayBag(BuildContext context, Item item) {
    final l10n = AppLocalizations.of(context);
    final identity = item.identity;
    if (identity == null || identity.trim().isEmpty) return;
    final today = DateTime.now();
    final existing =
        context.read<DailySuitePlanRepository>().getByDate(identity, today)
            ?.itemIds ??
        const <String>[];
    if (existing.contains(item.id)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.alreadyInTodayBag)));
      return;
    }
    context.read<SuiteBloc>().add(
      SetDailyBagItems(
        identity: identity,
        date: today,
        itemIds: [...existing, item.id],
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.addedToTodayBag)));
  }

  Future<void> _showMoveSheet(BuildContext context, Item item) async {
    final locState = context.read<LocationBloc>().state;
    if (locState is! LocationsLoaded) return;
    final spaceState = context.read<SpaceBloc>().state;
    final spacesById = spaceState is SpacesLoaded
        ? {for (final space in spaceState.spaces) space.id: space}
        : const <String, Space>{};
    String labelFor(Location loc) {
      final space = spacesById[loc.spaceId];
      return space == null ? loc.name : '${space.name} > ${loc.name}';
    }

    final sorted = List<Location>.of(locState.locations)
      ..sort(
        (left, right) => compareNames(
          leftName: labelFor(left),
          leftId: left.id,
          rightName: labelFor(right),
          rightId: right.id,
        ),
      );
    final destination = await showAdaptiveSheet<String>(
      context: context,
      title: AppLocalizations.of(context).moveToLocation,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: sorted
              .map(
                (loc) => ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(labelFor(loc)),
                  selected: loc.id == item.locationId,
                  trailing: loc.id == item.locationId
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, loc.id),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (destination != null &&
        destination != item.locationId &&
        context.mounted) {
      context.read<ItemBloc>().add(MoveItem(item.id, destination));
    }
  }

  Future<void> _showAddReminderDialog(BuildContext context, Item item) async {
    final l10n = AppLocalizations.of(context);
    final titleController = TextEditingController(text: item.name);
    final noteController = TextEditingController();
    final now = DateTime.now();
    DateTime remindAt;
    if (item.expiryDate != null) {
      final beforeExpiry = item.expiryDate!.subtract(const Duration(days: 7));
      remindAt = beforeExpiry.isAfter(now)
          ? DateTime(beforeExpiry.year, beforeExpiry.month, beforeExpiry.day, 9)
          : DateTime(now.year, now.month, now.day + 1, 9);
    } else {
      remindAt = DateTime(now.year, now.month, now.day + 1, 9);
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.setReminder),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const ValueKey('item_reminder_title_field'),
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: l10n.reminderTitle,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    labelText: l10n.reminderNote,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule),
                  title: Text(
                    remindAt
                        .toIso8601String()
                        .substring(0, 16)
                        .replaceFirst('T', ' '),
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: remindAt.isBefore(now) ? now : remindAt,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 3650)),
                    );
                    if (date != null && ctx.mounted) {
                      final time = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(remindAt),
                      );
                      setDialogState(() {
                        remindAt = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time?.hour ?? remindAt.hour,
                          time?.minute ?? remindAt.minute,
                        );
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const ValueKey('item_reminder_save_button'),
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (saved == true && context.mounted) {
      context.read<ReminderBloc>().add(
        AddReminder(
          title: titleController.text.trim(),
          note: noteController.text.trim().isEmpty
              ? null
              : noteController.text.trim(),
          remindAt: remindAt,
          itemId: item.id,
        ),
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.reminderAdded)));
    }
    titleController.dispose();
    noteController.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, Item item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteItem,
      message: l10n.deleteItemConfirm,
      confirmText: l10n.delete,
    );
    if (confirmed == true && context.mounted) {
      context.read<ItemBloc>().add(DeleteItem(item.id));
      if (context.canPop()) context.pop();
    }
  }

  String _buildCatPath(List<Category> cats, String id) {
    final parts = <String>[];
    String? cur = id;
    while (cur != null) {
      final c = cats.where((cc) => cc.id == cur).firstOrNull;
      if (c == null) break;
      parts.insert(0, c.name);
      cur = c.parentId;
    }
    return parts.join(' > ');
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.outOfStockLabel,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final String outOfStockLabel;
  final String decreaseTooltip;
  final String increaseTooltip;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isOutOfStock = quantity <= 0;
    return Container(
      decoration: BoxDecoration(
        color: isOutOfStock
            ? colors.errorContainer
            : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: const ValueKey('item_detail_qty_minus'),
            tooltip: decreaseTooltip,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove, size: 18),
            color: isOutOfStock ? colors.onErrorContainer : null,
            onPressed: onDecrement,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              isOutOfStock ? outOfStockLabel : '×$quantity',
              key: const ValueKey('item_detail_qty_value'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isOutOfStock ? colors.onErrorContainer : null,
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('item_detail_qty_plus'),
            tooltip: increaseTooltip,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add, size: 18),
            color: isOutOfStock ? colors.onErrorContainer : null,
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _LocationPathBuilder extends StatelessWidget {
  final String locationId;
  final String moveLabel;

  const _LocationPathBuilder({
    required this.locationId,
    required this.moveLabel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SpaceBloc, SpaceState>(
      builder: (context, spaceState) {
        final spacesById = spaceState is SpacesLoaded
            ? {for (final space in spaceState.spaces) space.id: space}
            : const <String, Space>{};
        return BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locState) {
            if (locState is LocationsLoaded) {
              final path = _buildPath(locState.locations, spacesById, locationId);
              return Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      path,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    moveLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  String _buildPath(
    List<Location> locations,
    Map<String, Space> spacesById,
    String locId,
  ) {
    final loc = locations.where((location) => location.id == locId).firstOrNull;
    if (loc == null) return '';
    final space = spacesById[loc.spaceId];
    return space == null ? loc.name : '${space.name} > ${loc.name}';
  }
}

class _ItemPhotoGallery extends StatelessWidget {
  final String itemId;
  final String itemName;

  const _ItemPhotoGallery({required this.itemId, required this.itemName});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ItemImageRepository>();
    final images = repo.getByItemId(itemId);

    if (images.isEmpty) {
      return Center(
        child: ItemThumbnail(
          size: 140,
          label: itemName,
          colorSeed: itemName,
        ),
      );
    }

    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemBuilder: (context, index) {
          final img = images[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => _showFullScreen(context, images, index),
              onLongPress: () => _showPhotoActions(context, img.filePath),
              child: Hero(
                tag: img.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(img.filePath),
                    width: 260,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFullScreen(
    BuildContext context,
    List<ItemImage> images,
    int initialIndex,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: images.length,
            itemBuilder: (_, i) {
              return Hero(
                tag: images[i].id,
                child: InteractiveViewer(
                  child: GestureDetector(
                    onLongPress: () =>
                        _showPhotoActions(context, images[i].filePath),
                    child: Center(child: Image.file(File(images[i].filePath))),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _saveToGallery(BuildContext context, String imagePath) async {
    final l10n = AppLocalizations.of(context);
    try {
      if (isDesktopPlatform) {
        final bytes = await File(imagePath).readAsBytes();
        final savedUri = await FilePicker.saveFile(
          fileName: p.basename(imagePath),
          bytes: bytes,
        );
        if (!context.mounted || savedUri == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoSavedToGallery)),
        );
        return;
      }
      final result = await SaverGallery.saveFile(
        filePath: imagePath,
        fileName: p.basename(imagePath),
        albumPath: 'Orangze',
        skipIfExists: false,
      );
      if (!context.mounted) return;
      final message = result.isSuccess
          ? l10n.photoSavedToGallery
          : l10n.photoSaveToGalleryFailed(
              result.errorMessage ?? 'Unknown error',
            );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.photoSaveToGalleryFailed('$error'))),
      );
    }
  }

  Future<void> _showPhotoActions(BuildContext context, String imagePath) async {
    final l10n = AppLocalizations.of(context);
    final shouldSave = await showAdaptiveSheet<bool>(
      context: context,
      title: l10n.photo,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.download),
          title: Text(l10n.savePhotoToGallery),
          onTap: () => Navigator.pop(sheetContext, true),
        ),
      ),
    );
    if (shouldSave == true && context.mounted) {
      await _saveToGallery(context, imagePath);
    }
  }
}

class _DesktopItemPhotoPane extends StatefulWidget {
  const _DesktopItemPhotoPane({
    required this.itemId,
    required this.itemName,
  });

  final String itemId;
  final String itemName;

  @override
  State<_DesktopItemPhotoPane> createState() => _DesktopItemPhotoPaneState();
}

class _DesktopItemPhotoPaneState extends State<_DesktopItemPhotoPane> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final repo = context.read<ItemImageRepository>();
    final images = repo.getByItemId(widget.itemId);

    if (images.isEmpty) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 320,
          child: Center(
            child: ItemThumbnail(
              size: 160,
              label: widget.itemName,
              colorSeed: widget.itemName,
            ),
          ),
        ),
      );
    }

    final safeIndex = _selectedIndex.clamp(0, images.length - 1);
    final current = images[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 1,
            child: InkWell(
              onTap: () => _openFullScreen(context, images, safeIndex),
              child: Hero(
                tag: current.id,
                child: Image.file(File(current.filePath), fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final img = images[index];
                final selected = index == safeIndex;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _selectedIndex = index),
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? colors.primary
                            : colors.outlineVariant,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.file(File(img.filePath), fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _saveImage(context, current.filePath),
          icon: const Icon(Icons.download_outlined, size: 18),
          label: Text(l10n.savePhotoToGallery),
        ),
      ],
    );
  }

  void _openFullScreen(
    BuildContext context,
    List<ItemImage> images,
    int initialIndex,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: images.length,
            itemBuilder: (_, i) => Hero(
              tag: images[i].id,
              child: InteractiveViewer(
                child: Center(child: Image.file(File(images[i].filePath))),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveImage(BuildContext context, String imagePath) async {
    final l10n = AppLocalizations.of(context);
    try {
      if (isDesktopPlatform) {
        final bytes = await File(imagePath).readAsBytes();
        final savedUri = await FilePicker.saveFile(
          fileName: p.basename(imagePath),
          bytes: bytes,
        );
        if (!context.mounted || savedUri == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.photoSavedToGallery)));
        return;
      }
      final result = await SaverGallery.saveFile(
        filePath: imagePath,
        fileName: p.basename(imagePath),
        albumPath: 'Orangze',
        skipIfExists: false,
      );
      if (!context.mounted) return;
      final message = result.isSuccess
          ? l10n.photoSavedToGallery
          : l10n.photoSaveToGalleryFailed(
              result.errorMessage ?? 'Unknown error',
            );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.photoSaveToGalleryFailed('$error'))),
      );
    }
  }
}
