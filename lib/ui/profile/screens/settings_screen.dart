import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/l10n.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          int themeModeIndex = 0;
          int themeColorIndex = 0;
          String localeStr = 'zh';
          List<String> identities = <String>['\u6211'];

          if (state is SettingsLoaded) {
            themeModeIndex = state.settings.themeMode;
            themeColorIndex = state.settings.themeColorIndex
                .clamp(0, AppTheme.palettes.length - 1);
            localeStr = state.settings.locale ?? 'zh';
            identities = state.settings.identities;
          }

          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(l10n.theme),
                subtitle: Text([
                  l10n.themeSystem,
                  l10n.themeLight,
                  l10n.themeDark,
                ][themeModeIndex]),
                onTap: () {
                  _showThemeModePicker(context, themeModeIndex);
                },
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('主题色'),
                subtitle: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ColorDot(color: AppTheme.palettes[themeColorIndex].color, size: 16),
                    const SizedBox(width: 8),
                    Text(AppTheme.palettes[themeColorIndex].label),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showColorPicker(context, themeColorIndex),
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(l10n.language),
                subtitle: Text(localeStr == 'zh' ? '中文' : 'English'),
                onTap: () {
                  context.read<SettingsBloc>().add(
                    UpdateLocale(localeStr == 'zh' ? 'en' : 'zh'),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: Text(l10n.identities),
                subtitle: Text(identities.join(', ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/identities'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.about),
                subtitle: const Text('Orangze v1.0.0'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showThemeModePicker(BuildContext context, int current) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.theme),
        children: [
          SimpleDialogOption(
            onPressed: () {
              context.read<SettingsBloc>().add(UpdateThemeMode(0));
              Navigator.pop(ctx);
            },
            child: Text(l10n.themeSystem),
          ),
          SimpleDialogOption(
            onPressed: () {
              context.read<SettingsBloc>().add(UpdateThemeMode(1));
              Navigator.pop(ctx);
            },
            child: Text(l10n.themeLight),
          ),
          SimpleDialogOption(
            onPressed: () {
              context.read<SettingsBloc>().add(UpdateThemeMode(2));
              Navigator.pop(ctx);
            },
            child: Text(l10n.themeDark),
          ),
        ],
      ),
    );
  }

  void _showColorPicker(BuildContext context, int current) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('选择主题色'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(AppTheme.palettes.length, (i) {
            final p = AppTheme.palettes[i];
            final selected = i == current;
            return GestureDetector(
              onTap: () {
                context.read<SettingsBloc>().add(UpdateThemeColor(i));
                Navigator.pop(ctx);
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: p.color,
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: selected
                      ? [BoxShadow(color: p.color.withAlpha(120), blurRadius: 8)]
                      : null,
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 24)
                    : null,
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;
  final double size;
  const _ColorDot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
