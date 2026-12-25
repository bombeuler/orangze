import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_event.dart';
import '../../../bloc/category/category_state.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../data/models/category.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/responsive_layout.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categories)),
      body: CenteredContentContainer(
        maxWidth: 800,
        child: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          if (state is! CategoriesLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = state.categories;
          final roots = categories.where((c) => c.parentId == null).toList()
            ..sort(
              (left, right) => compareNames(
                leftName: left.name,
                leftId: left.id,
                rightName: right.name,
                rightId: right.id,
              ),
            );

          if (roots.isEmpty) {
            return EmptyState(
              icon: Icons.category_outlined,
              message: l10n.noCategories,
              hint: l10n.noCategoriesHint,
              actionLabel: l10n.addCategory,
              onAction: () => _showAddDialog(context, null),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: roots.length,
            itemBuilder: (_, i) {
              final root = roots[i];
              final children =
                  categories.where((c) => c.parentId == root.id).toList()..sort(
                    (left, right) => compareNames(
                      leftName: left.name,
                      leftId: left.id,
                      rightName: right.name,
                      rightId: right.id,
                    ),
                  );

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.folder_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              root.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'add') {
                                _showAddDialog(context, root.id);
                              }
                              if (action == 'edit') {
                                _showEditDialog(context, root);
                              }
                              if (action == 'delete') {
                                _confirmDelete(context, root.id, root.name);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'add',
                                child: Text(l10n.addSubcategory),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(l10n.editCategory),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  l10n.delete,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (children.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: children.map((child) {
                            return InputChip(
                              label: Text(
                                child.name,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () => _showEditDialog(context, child),
                              onDeleted: () =>
                                  _confirmDelete(context, child.id, child.name),
                              deleteIcon: const Icon(Icons.close, size: 16),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, null),
        icon: const Icon(Icons.add),
        label: Text(l10n.addCategory),
      ),
    );
  }

  void _showAddDialog(BuildContext context, String? parentId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          parentId == null
              ? AppLocalizations.of(context).newRootCategory
              : AppLocalizations.of(context).newSubcategory,
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).categoryName,
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              context.read<CategoryBloc>().add(AddCategory(name, parentId));
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.of(context).save),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Category category) {
    final controller = TextEditingController(text: category.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).editCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).categoryName,
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              category.name = name;
              context.read<CategoryBloc>().add(UpdateCategory(category));
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.of(context).save),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id, String name) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteCategoryMessage(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<CategoryBloc>().add(DeleteCategory(id));
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}
