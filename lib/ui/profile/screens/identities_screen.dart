import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../l10n/l10n.dart';

class IdentitiesScreen extends StatefulWidget {
  const IdentitiesScreen({super.key});

  @override
  State<IdentitiesScreen> createState() => _IdentitiesScreenState();
}

class _IdentitiesScreenState extends State<IdentitiesScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is! SettingsLoaded) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.identities)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final identities = state.settings.identities;
        final activeIdentity = state.settings.activeIdentity;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.identities),
          ),
          body: Column(
            children: [
              if (activeIdentity == null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Row(
                    children: [
                      Icon(Icons.public, size: 18, color: Theme.of(context).colorScheme.outline),
                      const SizedBox(width: 8),
                      Text(
                        '当前显示全部物品',
                        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.outline),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  children: [
                    ...identities.map((id) {
                      final isActive = id == activeIdentity;
                      final colors = Theme.of(context).colorScheme;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        child: Card(
                          elevation: 0,
                          color: isActive ? colors.primaryContainer.withAlpha(60) : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isActive ? colors.primary : Colors.transparent,
                              width: isActive ? 1.5 : 0,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: isActive ? colors.primary : colors.surfaceContainerHighest,
                              child: Icon(
                                Icons.person,
                                size: 20,
                                color: isActive ? colors.onPrimary : colors.outline,
                              ),
                            ),
                            title: Text(
                              id,
                              style: TextStyle(
                                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isActive)
                                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                if (!isActive)
                                  TextButton(
                                    onPressed: () {
                                      context.read<SettingsBloc>().add(SwitchActiveIdentity(id));
                                    },
                                    child: const Text('切换', style: TextStyle(fontSize: 13)),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18, color: Colors.red),
                                  onPressed: identities.length <= 1
                                      ? null
                                      : () {
                                          final updated = List<String>.from(identities)..remove(id);
                                          context.read<SettingsBloc>().add(UpdateIdentities(updated));
                                          if (isActive) {
                                            context.read<SettingsBloc>().add(SwitchActiveIdentity(null));
                                          }
                                        },
                                ),
                              ],
                            ),
                            onTap: () {
                              if (!isActive) {
                                context.read<SettingsBloc>().add(SwitchActiveIdentity(id));
                              }
                            },
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  decoration: InputDecoration(
                                    hintText: '新身份名称',
                                    border: const OutlineInputBorder(),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              FilledButton.icon(
                                onPressed: () {
                                  final name = _controller.text.trim();
                                  if (name.isEmpty || identities.contains(name)) return;
                                  context.read<SettingsBloc>().add(
                                    UpdateIdentities([...identities, name]),
                                  );
                                  context.read<SettingsBloc>().add(SwitchActiveIdentity(name));
                                  _controller.clear();
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('创建'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
