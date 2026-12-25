import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/responsive_layout.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.language)),
      body: CenteredContentContainer(
        maxWidth: 800,
        child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is! SettingsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final locale = state.settings.locale ?? 'zh';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      value: 'zh',
                      groupValue: locale,
                      title: const Text('中文'),
                      onChanged: (value) => context.read<SettingsBloc>().add(
                        UpdateLocale(value!),
                      ),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      value: 'en',
                      groupValue: locale,
                      title: const Text('English'),
                      onChanged: (value) => context.read<SettingsBloc>().add(
                        UpdateLocale(value!),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}
