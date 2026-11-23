import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';

class SuitesListScreen extends StatelessWidget {
  const SuitesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.suites)),
      body: BlocBuilder<SuiteBloc, SuiteState>(
        builder: (context, state) {
          if (state is SuitesLoaded) {
            if (state.suites.isEmpty) {
              return EmptyState(
                icon: Icons.widgets_outlined,
                message: l10n.noSuites,
                hint: l10n.noSuitesHint,
                actionLabel: l10n.addSuite,
                onAction: () => context.push('/profile/suites/add'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: state.suites.length,
              itemBuilder: (context, index) {
                final suite = state.suites[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.widgets_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        suite.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${suite.memberItemIds.length} ${l10n.suiteMembers}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/profile/suites/${suite.id}'),
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/profile/suites/add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addSuite),
      ),
    );
  }
}
