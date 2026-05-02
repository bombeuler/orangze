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
                message: 'No suites yet',
                hint: l10n.noSuitesHint,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: state.suites.length,
              itemBuilder: (context, index) {
                final suite = state.suites[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.widgets, size: 32),
                    title: Text(suite.name),
                    subtitle: Text('${suite.memberItemIds.length} members'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile/suites/${suite.id}'),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/profile/suites/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
