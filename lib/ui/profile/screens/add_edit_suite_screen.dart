import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../l10n/l10n.dart';
import '../../common/screens/item_multi_select_picker_screen.dart';
import '../../common/widgets/responsive_layout.dart';

class AddEditSuiteScreen extends StatefulWidget {
  final String? suiteId;

  const AddEditSuiteScreen({super.key, this.suiteId});

  @override
  State<AddEditSuiteScreen> createState() => _AddEditSuiteScreenState();
}

class _AddEditSuiteScreenState extends State<AddEditSuiteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  List<String> _selectedItemIds = [];
  String? _coverItemId;
  bool _isSaving = false;

  bool get isEditing => widget.suiteId != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();

    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<SuiteBloc>().state;
        if (state is SuitesLoaded) {
          final suite = state.suites
              .where((s) => s.id == widget.suiteId)
              .firstOrNull;
          if (suite != null) {
            _nameController.text = suite.name;
            setState(() {
              _selectedItemIds = List.from(suite.memberItemIds);
              _coverItemId = suite.coverItemId;
            });
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<SuiteBloc, SuiteState>(
      listener: (context, state) {
        if (state is SuiteSaved) {
          if (context.canPop()) context.pop();
        } else if (state is SuiteError && _isSaving) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? l10n.editSuite : l10n.addSuite),
          actions: [
            TextButton(
              key: const ValueKey('suite_save_button'),
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? l10n.saving : l10n.save),
            ),
          ],
        ),
        body: CenteredContentContainer(
          maxWidth: 800,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const ValueKey('suite_name_field'),
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.suiteName,
                    hintText: l10n.suiteNameHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.enterSuiteName
                      : null,
                  autofocus: !isEditing,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.suiteMembers,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  l10n.itemsSelected(_selectedItemIds.length),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: _chooseItems,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(
                    _selectedItemIds.isEmpty
                        ? l10n.chooseSuiteItems
                        : l10n.editSelectedItems(_selectedItemIds.length),
                  ),
                ),
                if (_selectedItemIds.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.coverItem,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  BlocBuilder<ItemBloc, ItemState>(
                    builder: (context, state) {
                      final items = state is ItemsLoaded
                          ? state.items
                                .where(
                                  (item) => _selectedItemIds.contains(item.id),
                                )
                                .toList()
                          : const [];
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: items
                            .map(
                              (item) => ChoiceChip(
                                label: Text(item.name),
                                selected: _coverItemId == item.id,
                                onSelected: (_) =>
                                    setState(() => _coverItemId = item.id),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  void _save() {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final name = _nameController.text.trim();

    if (isEditing) {
      final state = context.read<SuiteBloc>().state;
      if (state is SuitesLoaded) {
        final suite = state.suites
            .where((s) => s.id == widget.suiteId)
            .firstOrNull;
        if (suite != null) {
          context.read<SuiteBloc>().add(
            UpdateSuite(
              id: suite.id,
              name: name,
              memberItemIds: _selectedItemIds,
              coverItemId: _coverItemId,
            ),
          );
        }
      }
    } else {
      context.read<SuiteBloc>().add(
        AddSuite(
          name: name,
          memberItemIds: _selectedItemIds,
          coverItemId: _coverItemId,
          identity: (context.read<SettingsBloc>().state as SettingsLoaded)
              .settings
              .activeIdentity!,
        ),
      );
    }
  }

  Future<void> _chooseItems() async {
    final settings = context.read<SettingsBloc>().state;
    if (settings is! SettingsLoaded || settings.settings.activeIdentity == null) {
      return;
    }
    final selected = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute(
        builder: (_) => ItemMultiSelectPickerScreen(
          identity: settings.settings.activeIdentity!,
          initialSelection: _selectedItemIds.toSet(),
          title: AppLocalizations.of(context).chooseSuiteItems,
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selectedItemIds = selected.toList();
      if (!_selectedItemIds.contains(_coverItemId)) {
        _coverItemId = _selectedItemIds.firstOrNull;
      }
    });
  }
}
