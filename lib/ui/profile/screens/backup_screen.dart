import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_event.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_event.dart';
import '../../../bloc/space/space_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_event.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/reminder/reminder_bloc.dart';
import '../../../bloc/reminder/reminder_event.dart';
import '../../../bloc/reminder/reminder_state.dart';
import '../../../data/services/backup_service.dart';
import '../../../l10n/l10n.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _inProgress = false;
  String _progressText = '';
  double _progressValue = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final backupService = context.read<BackupService>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backup)),
      body: BlocBuilder<SpaceBloc, SpaceState>(
        builder: (context, spaceState) {
          final spCount =
              spaceState is SpacesLoaded ? spaceState.spaces.length : 0;
          return BlocBuilder<LocationBloc, LocationState>(
            builder: (context, locState) {
              final locCount =
                  locState is LocationsLoaded ? locState.locations.length : 0;
              return BlocBuilder<ItemBloc, ItemState>(
                builder: (context, itemState) {
                  final itemCount =
                      itemState is ItemsLoaded ? itemState.items.length : 0;
                  return BlocBuilder<TagBloc, TagState>(
                    builder: (context, tagState) {
                      final tagCount =
                          tagState is TagsLoaded ? tagState.tags.length : 0;
                      return BlocBuilder<SuiteBloc, SuiteState>(
                        builder: (context, suiteState) {
                          final suiteCount = suiteState is SuitesLoaded
                              ? suiteState.suites.length
                              : 0;
                          return BlocBuilder<ReminderBloc, ReminderState>(
                            builder: (context, remState) {
                              final remCount = remState is RemindersLoaded
                                  ? remState.reminders.length
                                  : 0;

                              return _buildContent(
                                  context,
                                  l10n,
                                  backupService,
                                  spCount,
                                  locCount,
                                  itemCount,
                                  tagCount,
                                  suiteCount,
                                  remCount);
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    BackupService backupService,
    int sp, int loc, int item, int tag, int suite, int rem,
  ) {
    final schema = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: schema.primaryContainer.withAlpha(60),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Icon(Icons.inventory_2, size: 32, color: schema.primary),
                const SizedBox(height: 8),
                Text('Data Summary',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 20, runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _statChip(Icons.home, '$sp spaces'),
                    _statChip(Icons.folder, '$loc locations'),
                    _statChip(Icons.inventory_2, '$item items'),
                    _statChip(Icons.label, '$tag tags'),
                    _statChip(Icons.widgets, '$suite suites'),
                    _statChip(Icons.notifications, '$rem reminders'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Progress bar
          if (_inProgress) ...[
            LinearProgressIndicator(value: _progressValue),
            const SizedBox(height: 8),
            Text(_progressText,
                style: TextStyle(fontSize: 13, color: schema.outline)),
            const SizedBox(height: 16),
          ],

          const Spacer(),

          // Export button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _inProgress
                  ? null
                  : () => _export(context, backupService),
              icon: const Icon(Icons.upload),
              label: Text(l10n.exportData),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Import button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _inProgress
                  ? null
                  : () => _import(context, backupService),
              icon: const Icon(Icons.download),
              label: Text(l10n.importData),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.outline),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.outline)),
      ],
    );
  }

  Future<void> _export(BuildContext context, BackupService svc) async {
    setState(() {
      _inProgress = true;
      _progressText = 'Preparing...';
      _progressValue = 0;
    });

    final result = await svc.export(
      onProgress: (step, prog) {
        if (mounted) setState(() { _progressText = step; _progressValue = prog; });
      },
    );

    if (mounted) {
      setState(() { _inProgress = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.success
            ? '${AppLocalizations.of(context).exportSuccess}: ${result.filePath ?? ''}'
            : '${AppLocalizations.of(context).exportFailed}: ${result.message ?? ''}')),
      );
    }
  }

  Future<void> _import(BuildContext context, BackupService svc) async {
    final l10n = AppLocalizations.of(context);

    // First, pick file and preview
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty || result.files.first.path == null) return;

    final filePath = result.files.first.path!;

    // Preview
    final meta = await svc.preview(filePath);
    if (meta == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.importFailed)),
      );
      return;
    }

    if (mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.importData),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _metaRow('Version', meta!.version),
              _metaRow('Exported', meta.exportedAt.substring(0, 16).replaceAll('T', ' ')),
              const SizedBox(height: 8),
              Wrap(spacing: 16, runSpacing: 4, children: [
                _metaRow('Spaces', '${meta.spaceCount}'),
                _metaRow('Locations', '${meta.locationCount}'),
                _metaRow('Items', '${meta.itemCount}'),
                _metaRow('Images', '${meta.imageCount}'),
                _metaRow('Tags', '${meta.tagCount}'),
                _metaRow('Suites', '${meta.suiteCount}'),
                _metaRow('Reminders', '${meta.reminderCount}'),
              ]),
              const SizedBox(height: 4),
              _metaRow('File size', _formatSize(meta.fileSize)),
              const SizedBox(height: 12),
              Text('This will replace all current data.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w500)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.confirm)),
          ],
        ),
      );

      if (confirmed == true) {
        setState(() {
          _inProgress = true;
          _progressText = 'Importing...';
          _progressValue = 0;
        });

        final importResult = await svc.import(
          filePath: filePath,
          onProgress: (step, prog) {
            if (mounted) setState(() { _progressText = step; _progressValue = prog; });
          },
        );

        if (mounted) {
          setState(() { _inProgress = false; });
          if (importResult.success) {
            context.read<SpaceBloc>().add(LoadSpaces());
            context.read<LocationBloc>().add(LoadLocations());
            context.read<ItemBloc>().add(LoadItems());
            context.read<TagBloc>().add(LoadTags());
            context.read<SuiteBloc>().add(LoadSuites());
            context.read<ReminderBloc>().add(LoadReminders());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.importSuccess)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${l10n.importFailed}: ${importResult.message ?? ''}')),
            );
          }
        }
      }
    }
  }

  Widget _metaRow(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        Text(value, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
