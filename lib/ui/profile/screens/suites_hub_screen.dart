import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../data/models/suite.dart';
import '../../../data/models/item.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/repositories/item_image_repository.dart';
import '../../../data/repositories/daily_suite_plan_repository.dart';
import '../../../l10n/l10n.dart';
import '../../common/screens/item_multi_select_picker_screen.dart';
import '../../common/widgets/item_thumbnail.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';

class SuitesHubScreen extends StatefulWidget {
  const SuitesHubScreen({super.key});

  @override
  State<SuitesHubScreen> createState() => _SuitesHubScreenState();
}

class _SuitesHubScreenState extends State<SuitesHubScreen> {
  DateTime _date = _dateOnly(DateTime.now());
  bool _library = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous is SettingsLoaded &&
          current is SettingsLoaded &&
          previous.settings.activeIdentity != current.settings.activeIdentity,
      listener: (context, _) => context.read<SuiteBloc>().add(LoadSuites()),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          final identity = settingsState is SettingsLoaded
              ? settingsState.settings.activeIdentity
              : null;
          return BlocBuilder<SuiteBloc, SuiteState>(
            builder: (context, suiteState) {
              final suites = suiteState is SuitesLoaded
                  ? suiteState.suites
                  : <Suite>[];
              final dailyRepo = context.read<DailySuitePlanRepository>();
              final bag = identity == null
                  ? null
                  : dailyRepo.getByDate(identity, _date);
              final yesterdayDate = _date.subtract(const Duration(days: 1));
              final yesterdayBag = identity == null
                  ? null
                  : dailyRepo.getByDate(identity, yesterdayDate);
              return Scaffold(
                floatingActionButton: _library
                    ? FloatingActionButton.extended(
                        onPressed: () => context.push('/suites/add'),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.addSuite),
                      )
                    : null,
                body: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.isWideLayout ? 24 : 16,
                        12,
                        context.isWideLayout ? 24 : 16,
                        12,
                      ),
                      child: CenteredContentContainer(
                        maxWidth: 1160,
                        child: Row(
                          children: [
                            Expanded(
                              child: SegmentedButton<bool>(
                                segments: [
                                  ButtonSegment(
                                    value: false,
                                    icon: const Icon(Icons.today_outlined),
                                    label: Text(l10n.dailyPlan),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    icon: const Icon(Icons.widgets_outlined),
                                    label: Text(l10n.suiteLibrary),
                                  ),
                                ],
                                selected: {_library},
                                onSelectionChanged: (selection) {
                                  setState(() => _library = selection.first);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: l10n.selectDate,
                              icon: const Icon(Icons.calendar_month_outlined),
                              onPressed: () => _selectDate(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: _library
                          ? _SuiteLibrary(suites: suites)
                          : _DailyPlan(
                              date: _date,
                              itemIds: bag?.itemIds ?? const [],
                              checkedItemIds: bag?.checkedItemIds ?? const [],
                              yesterdayItemCount:
                                  yesterdayBag?.itemIds.length ?? 0,
                              onPrevious: () => setState(
                                () => _date = _date.subtract(
                                  const Duration(days: 1),
                                ),
                              ),
                              onNext: () => setState(
                                () =>
                                    _date = _date.add(const Duration(days: 1)),
                              ),
                              onToday: () => setState(
                                () => _date = _dateOnly(DateTime.now()),
                              ),
                              onAddFromSuites: identity == null
                                  ? null
                                  : () => _addFromSuites(
                                      context,
                                      identity,
                                      suites,
                                      bag?.itemIds ?? const [],
                                    ),
                              onAddItems: identity == null
                                  ? null
                                  : () => _addItems(
                                      context,
                                      identity,
                                      bag?.itemIds ?? const [],
                                    ),
                              onToggleChecked: identity == null
                                  ? null
                                  : (itemId) => context.read<SuiteBloc>().add(
                                      ToggleDailyBagItemChecked(
                                        identity: identity,
                                        date: _date,
                                        itemId: itemId,
                                      ),
                                    ),
                              onResetChecks: identity == null
                                  ? null
                                  : () => context.read<SuiteBloc>().add(
                                      ResetDailyBagChecks(
                                        identity: identity,
                                        date: _date,
                                      ),
                                    ),
                              onCopyYesterday: identity == null
                                  ? null
                                  : () => context.read<SuiteBloc>().add(
                                      CopyDailyBagFromDate(
                                        identity: identity,
                                        sourceDate: yesterdayDate,
                                        targetDate: _date,
                                      ),
                                    ),
                              onRemoveItem: identity == null
                                  ? null
                                  : (itemId) => _setBagItems(
                                      context,
                                      identity,
                                      (bag?.itemIds ?? const []).where(
                                        (id) => id != itemId,
                                      ),
                                    ),
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) {
      setState(() => _date = _dateOnly(selected));
    }
  }

  Future<void> _addFromSuites(
    BuildContext context,
    String identity,
    List<Suite> suites,
    List<String> currentItemIds,
  ) async {
    final selected = <String>{};
    await showAdaptiveSheet<void>(
      context: context,
      title: AppLocalizations.of(context).addFromSuites,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!sheetContext.isWideLayout) ...[
                  Text(
                    AppLocalizations.of(context).addFromSuites,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                ],
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: suites
                        .map(
                          (suite) => CheckboxListTile(
                            value: selected.contains(suite.id),
                            title: Text(suite.name),
                            subtitle: Text(
                              '${suite.memberItemIds.length} ${AppLocalizations.of(context).suiteMembers}',
                            ),
                            onChanged: (checked) => setSheetState(() {
                              if (checked == true) {
                                selected.add(suite.id);
                              } else {
                                selected.remove(suite.id);
                              }
                            }),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: Text(AppLocalizations.of(context).cancel),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        context.read<SuiteBloc>().add(
                          SetDailyBagItems(
                            identity: identity,
                            date: _date,
                            itemIds: {
                              ...currentItemIds,
                              ...suites
                                  .where((suite) => selected.contains(suite.id))
                                  .expand((suite) => suite.memberItemIds),
                            }.toList(),
                          ),
                        );
                        Navigator.pop(sheetContext);
                      },
                      child: Text(AppLocalizations.of(context).save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addItems(
    BuildContext context,
    String identity,
    List<String> currentItemIds,
  ) async {
    final selected = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute(
        builder: (_) => ItemMultiSelectPickerScreen(
          identity: identity,
          initialSelection: currentItemIds.toSet(),
          title: AppLocalizations.of(context).addDailyItems,
        ),
      ),
    );
    if (selected != null && context.mounted) {
      _setBagItems(context, identity, selected);
    }
  }

  void _setBagItems(
    BuildContext context,
    String identity,
    Iterable<String> itemIds,
  ) {
    context.read<SuiteBloc>().add(
      SetDailyBagItems(
        identity: identity,
        date: _date,
        itemIds: itemIds.toList(),
      ),
    );
  }
}

class _DailyPlan extends StatelessWidget {
  const _DailyPlan({
    required this.date,
    required this.itemIds,
    required this.checkedItemIds,
    required this.yesterdayItemCount,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onAddFromSuites,
    required this.onAddItems,
    required this.onToggleChecked,
    required this.onResetChecks,
    required this.onCopyYesterday,
    required this.onRemoveItem,
  });

  final DateTime date;
  final List<String> itemIds;
  final List<String> checkedItemIds;
  final int yesterdayItemCount;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback? onAddFromSuites;
  final VoidCallback? onAddItems;
  final ValueChanged<String>? onToggleChecked;
  final VoidCallback? onResetChecks;
  final VoidCallback? onCopyYesterday;
  final ValueChanged<String>? onRemoveItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return BlocBuilder<ItemBloc, ItemState>(
      builder: (context, itemState) {
        final byId = itemState is ItemsLoaded
            ? {for (final item in itemState.items) item.id: item}
            : const <String, Item>{};
        final items = itemIds.map((id) => byId[id]).whereType<Item>().toList();
        final checkedSet = checkedItemIds.toSet();
        final packedCount = items
            .where((item) => checkedSet.contains(item.id))
            .length;
        final locationState = context.watch<LocationBloc>().state;
        final locations = locationState is LocationsLoaded
            ? locationState.locations
            : <Location>[];
        final spaceState = context.watch<SpaceBloc>().state;
        final spaces = spaceState is SpacesLoaded
            ? spaceState.spaces
            : <Space>[];
        final primaryImages = context
            .read<ItemImageRepository>()
            .primaryByItemId();

        Widget buildDateNav() => Row(
          children: [
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        );

        Widget buildProgressCard() => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      packedCount == items.length
                          ? Icons.check_circle_rounded
                          : Icons.checklist_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        packedCount == items.length
                            ? '${l10n.packedProgress(packedCount, items.length)} · ${l10n.allPacked}'
                            : l10n.packedProgress(packedCount, items.length),
                        key: const ValueKey('daily_bag_progress_text'),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: items.isEmpty ? 0 : packedCount / items.length,
                    minHeight: 7,
                  ),
                ),
                if ((packedCount > 0 && onResetChecks != null) ||
                    (yesterdayItemCount > 0 && onCopyYesterday != null)) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    children: [
                      if (packedCount > 0 && onResetChecks != null)
                        TextButton(
                          key: const ValueKey('daily_bag_reset_checks_button'),
                          onPressed: onResetChecks,
                          child: Text(l10n.resetChecks),
                        ),
                      if (yesterdayItemCount > 0 && onCopyYesterday != null)
                        TextButton(
                          key: const ValueKey(
                            'daily_bag_copy_yesterday_button',
                          ),
                          onPressed: onCopyYesterday,
                          child: Text(l10n.copyYesterday),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );

        Widget buildChecklistItem(Item item) {
          final checked = checkedSet.contains(item.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Dismissible(
              key: ValueKey('daily_bag_dismiss_${item.id}'),
              direction: onRemoveItem == null
                  ? DismissDirection.none
                  : DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => onRemoveItem?.call(item.id),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('daily_bag_row_${item.id}'),
                  onTap: onToggleChecked == null
                      ? null
                      : () => onToggleChecked!(item.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          key: ValueKey('daily_bag_check_${item.id}'),
                          value: checked,
                          onChanged: onToggleChecked == null
                              ? null
                              : (_) => onToggleChecked!(item.id),
                        ),
                        Opacity(
                          opacity: checked ? 0.55 : 1,
                          child: ItemThumbnail(
                            imagePath: primaryImages[item.id]?.filePath,
                            size: 46,
                            label: item.name,
                            colorSeed: item.categoryId ?? item.name,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      decoration: checked
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: checked
                                          ? colors.onSurfaceVariant
                                          : null,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _buildLocationPath(
                                  item.locationId,
                                  locations,
                                  spaces,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: l10n.moreOptions,
                          onSelected: (action) {
                            if (action == 'detail') {
                              context.push('/items/${item.id}');
                            } else if (action == 'remove') {
                              onRemoveItem?.call(item.id);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'detail',
                              child: Text(l10n.viewDetails),
                            ),
                            PopupMenuItem(
                              value: 'remove',
                              child: Text(
                                l10n.removeFromDailyBag,
                                style: TextStyle(color: colors.error),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        if (context.useSplitLayout) {
          return CenteredContentContainer(
            maxWidth: 1160,
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  key: const ValueKey('daily_plan_desktop_sidebar'),
                  width: 320,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Column(
                              children: [
                                buildDateNav(),
                                if (!_sameDate(date, DateTime.now()))
                                  TextButton(
                                    onPressed: onToday,
                                    child: Text(l10n.today),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (items.isNotEmpty) buildProgressCard(),
                        FilledButton.icon(
                          onPressed: onAddFromSuites,
                          icon: const Icon(Icons.widgets_outlined),
                          label: Text(l10n.addFromSuites),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: onAddItems,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addItem),
                        ),
                        if (items.isEmpty &&
                            yesterdayItemCount > 0 &&
                            onCopyYesterday != null) ...[
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            key: const ValueKey(
                              'daily_bag_copy_yesterday_button',
                            ),
                            onPressed: onCopyYesterday,
                            icon: const Icon(
                              Icons.content_copy_outlined,
                              size: 18,
                            ),
                            label: Text(
                              l10n.copyYesterdayCount(yesterdayItemCount),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  key: const ValueKey('daily_plan_desktop_list'),
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              l10n.dailyBagEmpty,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 32),
                          children: items.map(buildChecklistItem).toList(),
                        ),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            buildDateNav(),
            if (!_sameDate(date, DateTime.now()))
              Align(
                alignment: Alignment.center,
                child: TextButton(onPressed: onToday, child: Text(l10n.today)),
              ),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onAddFromSuites,
                    icon: const Icon(Icons.widgets_outlined),
                    label: Text(l10n.addFromSuites),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: onAddItems,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addItem),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.dailyBagEmpty,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (yesterdayItemCount > 0 && onCopyYesterday != null) ...[
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        key: const ValueKey('daily_bag_copy_yesterday_button'),
                        onPressed: onCopyYesterday,
                        icon: const Icon(Icons.content_copy_outlined, size: 18),
                        label: Text(
                          l10n.copyYesterdayCount(yesterdayItemCount),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else ...[
              buildProgressCard(),
              ...items.map(buildChecklistItem),
            ],
          ],
        );
      },
    );
  }
}

class _SuiteLibrary extends StatelessWidget {
  const _SuiteLibrary({required this.suites});
  final List<Suite> suites;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (suites.isEmpty) return Center(child: Text(l10n.noSuites));
    if (context.isWideLayout) {
      return CenteredContentContainer(
        maxWidth: 1160,
        child: GridView.builder(
          key: const ValueKey('suite_library_desktop_grid'),
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 96),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 360,
            mainAxisExtent: 86,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: suites.length,
          itemBuilder: (_, index) {
            final suite = suites[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: Center(
                child: ListTile(
                  leading: const Icon(Icons.widgets_outlined),
                  title: Text(
                    suite.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${suite.memberItemIds.length} ${l10n.suiteMembers}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/suites/${suite.id}'),
                ),
              ),
            );
          },
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: suites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final suite = suites[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.widgets_outlined),
            title: Text(suite.name),
            subtitle: Text(
              '${suite.memberItemIds.length} ${l10n.suiteMembers}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/suites/${suite.id}'),
          ),
        );
      },
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

String _buildLocationPath(
  String locationId,
  List<Location> locations,
  List<Space> spaces,
) {
  final location = locations
      .where((value) => value.id == locationId)
      .firstOrNull;
  if (location == null) return '';
  final space = spaces
      .where((value) => value.id == location.spaceId)
      .firstOrNull;
  return space == null ? location.name : '${space.name} > ${location.name}';
}
