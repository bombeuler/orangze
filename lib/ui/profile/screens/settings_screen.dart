import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
          String localeStr = 'zh';

          if (state is SettingsLoaded) {
            themeModeIndex = state.settings.themeMode;
            localeStr = state.settings.locale ?? 'zh';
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
                  _showThemePicker(context, themeModeIndex);
                },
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

  void _showThemePicker(BuildContext context, int current) {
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
}
