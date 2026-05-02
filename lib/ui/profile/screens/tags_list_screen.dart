import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_event.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../data/models/tag.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/color_picker.dart';
import '../../common/widgets/confirm_dialog.dart';

class TagsListScreen extends StatelessWidget {
  const TagsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tagsManagement)),
      body: BlocBuilder<TagBloc, TagState>(
        builder: (context, state) {
          if (state is TagsLoaded) {
            if (state.tags.isEmpty) {
              return const EmptyState(
                icon: Icons.label_outline,
                message: 'No tags yet',
                hint: 'Tap + to create a tag',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: state.tags.length,
              itemBuilder: (context, index) {
                final tag = state.tags[index];
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(tag.color).withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        tag.name.isNotEmpty ? tag.name[0] : '?',
                        style: TextStyle(color: Color(tag.color), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  title: Text(tag.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () =>
                            context.push('/profile/tags/${tag.id}/edit'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () async {
                          final confirmed = await showConfirmDialog(
                            context,
                            title: l10n.deleteTag,
                            message: l10n.deleteTagConfirm,
                            confirmText: l10n.delete,
                          );
                          if (confirmed == true && context.mounted) {
                            context.read<TagBloc>().add(DeleteTag(tag.id));
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/profile/tags/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddEditTagScreen extends StatefulWidget {
  final String? tagId;

  const AddEditTagScreen({super.key, this.tagId});

  @override
  State<AddEditTagScreen> createState() => _AddEditTagScreenState();
}

class _AddEditTagScreenState extends State<AddEditTagScreen> {
  late final TextEditingController _nameController;
  int _selectedColor = Colors.teal.value;

  bool get isEditing => widget.tagId != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();

    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<TagBloc>().state;
        if (state is TagsLoaded) {
          final tag = state.tags
              .where((t) => t.id == widget.tagId)
              .firstOrNull;
          if (tag != null) {
            _nameController.text = tag.name;
            setState(() => _selectedColor = tag.color);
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
        title: Text(isEditing ? l10n.editTag : l10n.addTag),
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
                labelText: l10n.tagName,
                hintText: l10n.tagNameHint,
                border: const OutlineInputBorder(),
              ),
              autofocus: !isEditing,
            ),
            const SizedBox(height: 24),
            Text(l10n.selectColor, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ColorPicker(
              selectedColor: _selectedColor,
              onColorSelected: (color) => setState(() => _selectedColor = color),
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
      final state = context.read<TagBloc>().state;
      if (state is TagsLoaded) {
        final tag = state.tags
            .where((t) => t.id == widget.tagId)
            .firstOrNull;
        if (tag != null) {
          tag.name = name;
          tag.color = _selectedColor;
          context.read<TagBloc>().add(UpdateTag(tag));
        }
      }
    } else {
      context.read<TagBloc>().add(AddTag(name, _selectedColor));
    }

    if (context.canPop()) context.pop();
  }
}
