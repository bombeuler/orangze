import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/responsive_layout.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: CenteredContentContainer(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              final identity = state is SettingsLoaded
                  ? state.settings.activeIdentity
                  : null;
              final identityIndex = state is SettingsLoaded
                  ? state.settings.identities.indexOf(identity ?? '')
                  : -1;
              final avatarPath =
                  state is SettingsLoaded &&
                      identityIndex >= 0 &&
                      identityIndex < state.settings.identityAvatars.length
                  ? state.settings.identityAvatars[identityIndex]
                  : null;
              return Card(
                child: ListTile(
                  key: const ValueKey('identity_switcher'),
                  contentPadding: const EdgeInsets.all(16),
                  leading: ProfileAvatar(
                    identity: identity ?? 'O',
                    avatarPath: avatarPath,
                  ),
                  title: Text(identity ?? l10n.identities),
                  subtitle: Text(l10n.identities),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/identities'),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          _Section(
            title: l10n.theme,
            children: [
              _ProfileRow(
                Icons.palette_outlined,
                l10n.theme,
                '/profile/appearance',
              ),
              _ProfileRow(
                Icons.language_outlined,
                l10n.language,
                '/profile/language',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _Section(
            title: l10n.categories,
            children: [
              _ProfileRow(
                Icons.category_outlined,
                l10n.categories,
                '/profile/categories',
              ),
              _ProfileRow(
                Icons.label_outline,
                l10n.tagsManagement,
                '/profile/tags',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _Section(
            title: l10n.reminders,
            children: [
              _ProfileRow(
                Icons.notifications_outlined,
                l10n.reminders,
                '/profile/reminders',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _Section(
            title: l10n.backup,
            children: [
              _ProfileRow(
                Icons.backup_outlined,
                l10n.backup,
                '/profile/backup',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _Section(
            title: l10n.about,
            children: [
              _ProfileRow(Icons.info_outline, l10n.about, '/profile/about'),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.identity, this.avatarPath});

  final String identity;
  final String? avatarPath;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarPath != null && File(avatarPath!).existsSync();
    return CircleAvatar(
      radius: 25,
      backgroundImage: hasAvatar ? FileImage(File(avatarPath!)) : null,
      child: hasAvatar ? null : Text(identity.characters.first),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        Card(child: Column(children: children)),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;

  const _ProfileRow(this.icon, this.title, this.route);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(route),
    );
  }
}
