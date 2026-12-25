import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../core/utils/image_utils.dart';
import '../../../data/services/identity_service.dart';
import '../../../data/services/image_service.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';

class IdentitiesScreen extends StatelessWidget {
  const IdentitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is! SettingsLoaded) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.identities)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final settings = state.settings;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.identities)),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showIdentityDialog(context),
            child: const Icon(Icons.add),
          ),
          body: CenteredContentContainer(
            maxWidth: 800,
            child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 14, color: colors.primary),
                    const SizedBox(width: 6),
                    Text(
                      l10n.currentIdentity(settings.activeIdentity ?? ''),
                      style: TextStyle(fontSize: 12, color: colors.outline),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: settings.identities.length,
                  itemBuilder: (context, index) {
                    final name = settings.identities[index];
                    final avatar = settings.identityAvatars[index];
                    final active = name == settings.activeIdentity;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _IdentityCard(
                        label: name,
                        avatarPath: avatar,
                        subtitle: active
                            ? l10n.identityInUse
                            : l10n.identityTapToSwitch,
                        isActive: active,
                        onTap: () => context.read<SettingsBloc>().add(
                          SwitchActiveIdentity(name),
                        ),
                        onMenu: () => _showIdentityActions(
                          context,
                          name: name,
                          avatarPath: avatar,
                          canDelete: settings.identities.length > 1,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }

  Future<void> _showIdentityActions(
    BuildContext context, {
    required String name,
    required String? avatarPath,
    required bool canDelete,
  }) async {
    final action = await showAdaptiveSheet<_IdentityAction>(
      context: context,
      title: name,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(AppLocalizations.of(context).editIdentity),
              onTap: () => Navigator.pop(sheetContext, _IdentityAction.edit),
            ),
            if (canDelete)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(AppLocalizations.of(context).deleteIdentity),
                onTap: () =>
                    Navigator.pop(sheetContext, _IdentityAction.delete),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    await Future<void>.delayed(kThemeAnimationDuration);
    if (!context.mounted) return;
    if (action == _IdentityAction.edit) {
      await _showIdentityDialog(context, name: name, avatarPath: avatarPath);
    } else {
      await _showDeleteDialog(context, name);
    }
  }

  Future<void> _showIdentityDialog(
    BuildContext context, {
    String? name,
    String? avatarPath,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            _IdentityEditorScreen(name: name, avatarPath: avatarPath),
      ),
    );
    if (saved == true && context.mounted) {
      context.read<SettingsBloc>().add(LoadSettings());
    }
  }

  Future<void> _showDeleteDialog(BuildContext context, String name) async {
    final l10n = AppLocalizations.of(context);
    final settings =
        (context.read<SettingsBloc>().state as SettingsLoaded).settings;
    final candidates = settings.identities
        .where((identity) => identity != name)
        .toList();
    var target = settings.activeIdentity != name
        ? settings.activeIdentity!
        : candidates.first;
    final service = context.read<IdentityService>();
    final count = service.itemCount(name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.deleteIdentity),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.deleteIdentityMessage(name, count)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: target,
                items: candidates
                    .map(
                      (identity) => DropdownMenuItem(
                        value: identity,
                        child: Text(identity),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setDialogState(() => target = value!),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton.tonal(
              onPressed: () async {
                await service.delete(name, target);
                if (dialogContext.mounted) Navigator.pop(dialogContext, true);
              },
              child: Text(l10n.moveAndDelete),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<SettingsBloc>().add(LoadSettings());
    }
  }
}

enum _IdentityAction { edit, delete }

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.label,
    required this.avatarPath,
    required this.subtitle,
    required this.isActive,
    required this.onTap,
    required this.onMenu,
  });

  final String label;
  final String? avatarPath;
  final String subtitle;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: isActive
          ? colors.primaryContainer.withAlpha(50)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? colors.primary.withAlpha(120)
                  : colors.outlineVariant.withAlpha(80),
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              _Avatar(name: label, path: avatarPath),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: colors.outline),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Icon(Icons.check_circle, size: 22, color: colors.primary),
              IconButton(onPressed: onMenu, icon: const Icon(Icons.more_vert)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.path, this.radius = 24});

  final String name;
  final String? path;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final hasFile = path != null && File(path!).existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: _avatarColor(name),
      backgroundImage: hasFile ? FileImage(File(path!)) : null,
      child: hasFile
          ? null
          : Text(
              name.isEmpty ? '?' : name.characters.first,
              style: TextStyle(
                color: Colors.white,
                fontSize: radius * .8,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}

class _IdentityEditorScreen extends StatefulWidget {
  const _IdentityEditorScreen({this.name, this.avatarPath});

  final String? name;
  final String? avatarPath;

  @override
  State<_IdentityEditorScreen> createState() => _IdentityEditorScreenState();
}

class _IdentityEditorScreenState extends State<_IdentityEditorScreen> {
  late final TextEditingController _controller;
  late String? _avatarPath;
  var _pickedAvatar = false;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name);
    _avatarPath = widget.avatarPath;
  }

  @override
  void dispose() {
    if (!_saving && _pickedAvatar && _avatarPath != null) {
      deleteImageFile(_avatarPath!);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.name == null ? l10n.createIdentity : l10n.editIdentity,
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.save),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(48),
              onTap: _pickAvatar,
              child: _Avatar(
                name: _controller.text,
                path: _avatarPath,
                radius: 48,
              ),
            ),
            if (_avatarPath != null)
              TextButton.icon(
                onPressed: _saving ? null : _removeAvatar,
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.removeAvatar),
              ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: widget.name == null,
              decoration: InputDecoration(
                labelText: l10n.identityName,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final path = await context.read<ImageService>().pickIdentityAvatar();
    if (!mounted) {
      if (path != null) await deleteImageFile(path);
      return;
    }
    if (path == null) return;
    if (_pickedAvatar && _avatarPath != null) {
      await deleteImageFile(_avatarPath!);
    }
    setState(() {
      _avatarPath = path;
      _pickedAvatar = true;
    });
  }

  Future<void> _removeAvatar() async {
    if (_pickedAvatar && _avatarPath != null) {
      await deleteImageFile(_avatarPath!);
    }
    setState(() {
      _avatarPath = null;
      _pickedAvatar = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final service = context.read<IdentityService>();
      if (widget.name == null) {
        await service.create(_controller.text, avatarPath: _avatarPath);
      } else {
        await service.rename(
          widget.name!,
          _controller.text,
          avatarPath: _avatarPath,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message?.toString() ?? 'Invalid identity'),
        ),
      );
    }
  }
}

Color _avatarColor(String name) {
  const colors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.pink,
    Colors.amber,
    Colors.indigo,
    Colors.brown,
    Colors.red,
    Colors.teal,
    Colors.deepPurple,
  ];
  return colors[name.hashCode.abs() % colors.length].shade400;
}
