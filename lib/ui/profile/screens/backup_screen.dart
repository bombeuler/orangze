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
import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_event.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../data/services/backup_service.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/responsive_layout.dart';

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
      body: CenteredContentContainer(
        maxWidth: 800,
        child: BlocBuilder<SpaceBloc, SpaceState>(
        builder: (context, spaceState) {
          final spCount = spaceState is SpacesLoaded
              ? spaceState.spaces.length
              : 0;
          return BlocBuilder<LocationBloc, LocationState>(
            builder: (context, locState) {
              final locCount = locState is LocationsLoaded
                  ? locState.locations.length
                  : 0;
              return BlocBuilder<ItemBloc, ItemState>(
                builder: (context, itemState) {
                  final itemCount = itemState is ItemsLoaded
                      ? itemState.items.length
                      : 0;
                  return BlocBuilder<TagBloc, TagState>(
                    builder: (context, tagState) {
                      final tagCount = tagState is TagsLoaded
                          ? tagState.tags.length
                          : 0;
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
                                remCount,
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
          );
        },
      ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    BackupService backupService,
    int sp,
    int loc,
    int item,
    int tag,
    int suite,
    int rem,
  ) {
    final schema = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          l10n.backupOverview,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: schema.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: schema.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.backupContents,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    _statChip(Icons.home_outlined, '$sp ${l10n.spacesTitle}'),
                    _statChip(Icons.folder_outlined, '$loc ${l10n.locations}'),
                    _statChip(
                      Icons.inventory_2_outlined,
                      '$item ${l10n.items}',
                    ),
                    _statChip(Icons.label_outline, '$tag ${l10n.tags}'),
                    _statChip(Icons.widgets_outlined, '$suite ${l10n.suites}'),
                    _statChip(
                      Icons.notifications_outlined,
                      '$rem ${l10n.reminders}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        if (_inProgress) ...[
          Card(
            color: schema.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _progressText,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: _progressValue),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        _BackupActionCard(
          icon: Icons.file_upload_outlined,
          title: l10n.exportData,
          description: l10n.exportBackupDescription,
          buttonLabel: l10n.exportData,
          onPressed: _inProgress ? null : () => _export(backupService),
        ),
        const SizedBox(height: 12),
        _BackupActionCard(
          icon: Icons.restore_outlined,
          title: l10n.importData,
          description: l10n.importBackupDescription,
          buttonLabel: l10n.importData,
          destructive: true,
          onPressed: _inProgress ? null : () => _import(backupService),
        ),
      ],
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Future<void> _export(BackupService svc) async {
    setState(() {
      _inProgress = true;
      _progressText = AppLocalizations.of(context).preparingBackup;
      _progressValue = 0;
    });

    final result = await svc.export(
      onProgress: (step, prog) {
        if (mounted) {
          setState(() {
            _progressText = step;
            _progressValue = prog;
          });
        }
      },
    );

    if (!mounted) return;
    setState(() => _inProgress = false);
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? l10n.exportSuccess
              : '${l10n.exportFailed}: ${result.message ?? ''}',
        ),
      ),
    );
  }

  Future<void> _import(BackupService svc) async {
    // First, pick file and preview
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['orangze', 'zip'],
    );
    if (picked == null || picked.path == null) {
      return;
    }

    final filePath = picked.path!;

    // Preview
    final meta = await svc.preview(filePath);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (meta == null) {
      final reason = svc.lastPreviewError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reason == null
                ? l10n.importFailed
                : '${l10n.importFailed}: $reason',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.importData),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _metaRow(l10n.version, meta.version),
              _metaRow(
                l10n.backupExportedAt,
                _formatExportedAt(meta.exportedAt),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _metaRow(l10n.spacesTitle, '${meta.spaceCount}'),
                  _metaRow(l10n.locations, '${meta.locationCount}'),
                  _metaRow(l10n.items, '${meta.itemCount}'),
                  _metaRow(l10n.backupImages, '${meta.imageCount}'),
                  _metaRow(l10n.tags, '${meta.tagCount}'),
                  _metaRow(l10n.suites, '${meta.suiteCount}'),
                  _metaRow(l10n.reminders, '${meta.reminderCount}'),
                ],
              ),
              const SizedBox(height: 4),
              _metaRow(l10n.backupFileSize, _formatSize(meta.fileSize)),
              const SizedBox(height: 12),
              Text(
                l10n.replaceCurrentDataWarning,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    setState(() {
      _inProgress = true;
      _progressText = l10n.importingBackup;
      _progressValue = 0;
    });

    final importResult = await svc.import(
      filePath: filePath,
      onProgress: (step, prog) {
        if (mounted) {
          setState(() {
            _progressText = step;
            _progressValue = prog;
          });
        }
      },
    );

    if (!mounted) return;
    setState(() => _inProgress = false);
    if (importResult.success) {
      context.read<SpaceBloc>().add(LoadSpaces());
      context.read<LocationBloc>().add(LoadLocations());
      context.read<ItemBloc>().add(LoadItems());
      context.read<TagBloc>().add(LoadTags());
      context.read<SuiteBloc>().add(LoadSuites());
      context.read<ReminderBloc>().add(LoadReminders());
      context.read<CategoryBloc>().add(LoadCategories());
      context.read<SettingsBloc>().add(LoadSettings());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).importSuccess)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context).importFailed}: ${importResult.message ?? ''}',
          ),
        ),
      );
    }
  }

  Widget _metaRow(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        Text(value, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatExportedAt(String value) =>
      value.length >= 16 ? value.substring(0, 16).replaceAll('T', ' ') : value;
}

class _BackupActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final bool destructive;
  final VoidCallback? onPressed;

  const _BackupActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = destructive ? colors.error : colors.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withAlpha(28),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: destructive
                  ? OutlinedButton.icon(
                      onPressed: onPressed,
                      icon: Icon(icon),
                      label: Text(buttonLabel),
                    )
                  : FilledButton.icon(
                      onPressed: onPressed,
                      icon: Icon(icon),
                      label: Text(buttonLabel),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
