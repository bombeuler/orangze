import 'package:flutter/material.dart';
import '../../../l10n/l10n.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: Text(l10n.tagsManagement),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/tags'),
          ),
          ListTile(
            leading: const Icon(Icons.widgets_outlined),
            title: Text(l10n.suites),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/suites'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.reminders),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/reminders'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(l10n.backup),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/backup'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.settings),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/settings'),
          ),
        ],
      ),
    );
  }
}
