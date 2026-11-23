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
import '../../../data/models/item_image.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/repositories/item_image_repository.dart';
import '../../../data/repositories/daily_suite_plan_repository.dart';
import '../../../l10n/l10n.dart';
import '../../common/screens/item_multi_select_picker_screen.dart';
import '../../common/widgets/item_thumbnail.dart';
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
              final bag = identity == null
                  ? null
                  : DailySuitePlanRepository().getByDate(identity, _date);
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
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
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
                    Expanded(
                      child: _library
                          ? _SuiteLibrary(suites: suites)
                          : _DailyPlan(
                              date: _date,
                              itemIds: bag?.itemIds ?? const [],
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context).addFromSuites,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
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
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onAddFromSuites,
    required this.onAddItems,
    required this.onRemoveItem,
  });

  final DateTime date;
  final List<String> itemIds;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback? onAddFromSuites;
  final VoidCallback? onAddItems;
  final ValueChanged<String>? onRemoveItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ItemBloc, ItemState>(
      builder: (context, itemState) {
        final byId = itemState is ItemsLoaded
            ? {for (final item in itemState.items) item.id: item}
            : const <String, Item>{};
        final items = itemIds.map((id) => byId[id]).whereType<Item>().toList();
        final locationState = context.watch<LocationBloc>().state;
        final locations = locationState is LocationsLoaded
            ? locationState.locations
            : <Location>[];
        final spaceState = context.watch<SpaceBloc>().state;
        final spaces = spaceState is SpacesLoaded
            ? spaceState.spaces
            : <Space>[];
        final primaryImages = <String, ItemImage>{};
        for (final image in ItemImageRepository().getAll()) {
          final current = primaryImages[image.itemId];
          if (current == null || image.sortOrder < current.sortOrder) {
            primaryImages[image.itemId] = image;
          }
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Row(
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
            ),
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
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(l10n.dailyBagEmpty)),
              )
            else ...[
              Text(
                l10n.dailyBagItemsCount(items.length),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              ...items.map(
                (item) => ListTile(
                  leading: ItemThumbnail(
                    imagePath: primaryImages[item.id]?.filePath,
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    _buildLocationPath(item.locationId, locations, spaces),
                  ),
                  trailing: IconButton(
                    tooltip: l10n.removeFromDailyBag,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: onRemoveItem == null
                        ? null
                        : () => onRemoveItem!(item.id),
                  ),
                  onTap: () => context.push('/items/${item.id}'),
                ),
              ),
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
