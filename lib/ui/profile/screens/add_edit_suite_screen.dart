import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_state.dart';
import '../../../data/models/suite.dart';
import '../../../data/models/item.dart';
import '../../../l10n/l10n.dart';

class AddEditSuiteScreen extends StatefulWidget {
  final String? suiteId;

  const AddEditSuiteScreen({super.key, this.suiteId});

  @override
  State<AddEditSuiteScreen> createState() => _AddEditSuiteScreenState();
}

class _AddEditSuiteScreenState extends State<AddEditSuiteScreen> {
  late final TextEditingController _nameController;
  List<String> _selectedItemIds = [];
  String? _coverItemId;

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

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editSuite : l10n.addSuite),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.suiteName,
                hintText: l10n.suiteNameHint,
                border: const OutlineInputBorder(),
              ),
              autofocus: !isEditing,
            ),
            const SizedBox(height: 24),
            Text(l10n.suiteMembers, style: Theme.of(context).textTheme.titleSmall),
            Text(
              '${_selectedItemIds.length} items selected',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
            const SizedBox(height: 8),

            // Items picker
            BlocBuilder<ItemBloc, ItemState>(
              builder: (context, state) {
                if (state is ItemsLoaded) {
                  return Column(
                    children: state.items.map((item) {
                      final isSelected = _selectedItemIds.contains(item.id);
                      return CheckboxListTile(
                        title: Text(item.name),
                        subtitle: Text(item.note ?? ''),
                        value: isSelected,
                        secondary: GestureDetector(
                          onTap: () {
                            if (isSelected) {
                              setState(() => _coverItemId = item.id);
                            }
                          },
                          child: Icon(
                            _coverItemId == item.id
                                ? Icons.photo_camera
                                : Icons.photo_camera_outlined,
                            size: 20,
                            color: _coverItemId == item.id
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                        ),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedItemIds.add(item.id);
                              _coverItemId ??= item.id;
                            } else {
                              _selectedItemIds.remove(item.id);
                              if (_coverItemId == item.id) {
                                _coverItemId = _selectedItemIds.isNotEmpty
                                    ? _selectedItemIds.first
                                    : null;
                              }
                            }
                          });
                        },
                      );
                    }).toList(),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    if (isEditing) {
      final state = context.read<SuiteBloc>().state;
      if (state is SuitesLoaded) {
        final suite = state.suites
            .where((s) => s.id == widget.suiteId)
            .firstOrNull;
        if (suite != null) {
          suite.name = name;
          suite.memberItemIds = _selectedItemIds;
          suite.coverItemId = _coverItemId;
          context.read<SuiteBloc>().add(UpdateSuite(suite));
        }
      }
    } else {
      context.read<SuiteBloc>().add(
            AddSuite(
              name: name,
              memberItemIds: _selectedItemIds,
              coverItemId: _coverItemId,
            ),
          );
    }

    if (context.canPop()) context.pop();
  }
}
