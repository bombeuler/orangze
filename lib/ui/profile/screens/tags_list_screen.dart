import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_event.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/color_picker.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/responsive_layout.dart';

class TagsListScreen extends StatelessWidget {
  const TagsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tagsManagement)),
      body: CenteredContentContainer(
        maxWidth: 800,
        child: BlocBuilder<TagBloc, TagState>(
        builder: (context, state) {
          if (state is TagsLoaded) {
            if (state.tags.isEmpty) {
              return EmptyState(
                icon: Icons.label_outline,
                message: l10n.noTags,
                hint: l10n.noTagsHint,
                actionLabel: l10n.addTag,
                onAction: () => context.push('/profile/tags/add'),
              );
            }

            final tags = List.of(state.tags)
              ..sort(
                (left, right) => compareNames(
                  leftName: left.name,
                  leftId: left.id,
                  rightName: right.name,
                  rightId: right.id,
                ),
              );
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: tags.length,
              itemBuilder: (context, index) {
                final tag = tags[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Color(tag.color).withAlpha(30),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.label_outline,
                          color: Color(tag.color),
                        ),
                      ),
                      title: Text(
                        tag.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      trailing: PopupMenuButton<String>(
                        tooltip: l10n.moreOptions,
                        onSelected: (action) async {
                          if (action == 'edit') {
                            context.push('/profile/tags/${tag.id}/edit');
                            return;
                          }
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
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(l10n.editTag),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              l10n.deleteTag,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/profile/tags/add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addTag),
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
  int _selectedColor = 0xFF4CAF50;

  bool get isEditing => widget.tagId != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();

    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<TagBloc>().state;
        if (state is TagsLoaded) {
          final tag = state.tags.where((t) => t.id == widget.tagId).firstOrNull;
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
        actions: [FilledButton(onPressed: _save, child: Text(l10n.save))],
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
            Text(
              l10n.selectColor,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            ColorPicker(
              selectedColor: _selectedColor,
              onColorSelected: (color) =>
                  setState(() => _selectedColor = color),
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
        final tag = state.tags.where((t) => t.id == widget.tagId).firstOrNull;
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
