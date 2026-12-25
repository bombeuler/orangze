import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_event.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../bloc/quick_record/quick_record_bloc.dart';
import '../../../bloc/quick_record/quick_record_event.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_event.dart';
import '../../../bloc/category/category_state.dart';
import '../../../data/models/category.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/tag_repository.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../data/services/image_service.dart';
import '../../../../data/services/item_image_edit_service.dart';
import '../../../../data/repositories/item_image_repository.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/photo_grid.dart';
import '../../common/widgets/icon_picker.dart';
import '../../common/widgets/color_picker.dart';
import '../../common/widgets/tag_chip.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/image_picker_sheet.dart';
import '../../common/widgets/responsive_layout.dart';

class AddEditItemScreen extends StatefulWidget {
  final String? itemId;
  final String? locationId;

  const AddEditItemScreen({super.key, this.itemId, this.locationId});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocusNode = FocusNode();
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  late final ImageService _imageService;
  late final ItemImageRepository _imageRepo;

  bool _isFrequent = false;
  DateTime? _expiryDate;
  List<String> _selectedTagIds = [];
  String? _selectedLocationId;
  String? _selectedIdentity;
  String? _selectedCategoryId;
  List<String> _imagePaths = [];
  List<String> _originalImagePaths = [];
  late String _itemId; // Pre-generated for new items so photos can link to it
  bool _saved = false;
  bool _isSaving = false;
  bool _saveAndContinue = false;
  String _lastSavedName = '';

  bool get isEditing => widget.itemId != null;

  @override
  void initState() {
    super.initState();
    _imageService = context.read<ImageService>();
    _imageRepo = context.read<ItemImageRepository>();
    _nameController = TextEditingController();
    _noteController = TextEditingController();
    _selectedLocationId = widget.locationId;

    if (isEditing) {
      _itemId = widget.itemId!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<ItemBloc>().state;
        if (state is ItemsLoaded) {
          final item = state.items
              .where((i) => i.id == widget.itemId)
              .firstOrNull;
          if (item != null) {
            _nameController.text = item.name;
            _noteController.text = item.note ?? '';
            _quantityController.text = item.quantity.toString();
            setState(() {
              _isFrequent = item.isFrequent;
              _expiryDate = item.expiryDate;
              _selectedTagIds = List.from(item.tags);
              _selectedLocationId = item.locationId;
              _selectedIdentity = item.identity;
              _selectedCategoryId = item.categoryId;
            });
          }
        }
        // Load existing photos
        final existingImages = _imageRepo.getByItemId(widget.itemId!);
        if (existingImages.isNotEmpty) {
          setState(() {
            _imagePaths = existingImages.map((img) => img.filePath).toList();
            _originalImagePaths = List<String>.from(_imagePaths);
          });
        }
      });
    } else {
      _itemId = generateId();
      // Load last used location from QuickRecordBloc + active identity
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final qr = context.read<QuickRecordBloc>().state;
        if (qr.lastUsedLocationId != null && _selectedLocationId == null) {
          setState(() {
            _selectedLocationId = qr.lastUsedLocationId;
          });
        }
        final settings = context.read<SettingsBloc>().state;
        if (settings is SettingsLoaded &&
            settings.settings.activeIdentity != null) {
          setState(() {
            _selectedIdentity = settings.settings.activeIdentity;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    if (!_saved) {
      unawaited(
        ItemImageEditService(
          _imageRepo,
        ).discardNewPaths(_originalImagePaths, _imagePaths),
      );
    }
    _nameFocusNode.dispose();
    _nameController.dispose();
    _noteController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<ItemBloc, ItemState>(
      listener: (context, state) {
        if (state is ItemSaved && _isSaving) {
          _commitImagesAndClose();
        } else if (state is ItemError && _isSaving) {
          setState(() {
            _isSaving = false;
            _saveAndContinue = false;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? l10n.editItem : l10n.addItem),
          actions: [
            TextButton(
              key: const ValueKey('item_save_button'),
              onPressed: _isSaving ? null : () => _save(),
              child: Text(_isSaving ? l10n.saving : l10n.save),
            ),
          ],
        ),
        bottomNavigationBar: isEditing
            ? null
            : SafeArea(
                child: CenteredContentContainer(
                  maxWidth: 800,
                  shrinkWrapHeight: true,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('item_save_and_continue_button'),
                          onPressed: _isSaving
                              ? null
                              : () => _save(continueAdding: true),
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          label: Text(l10n.saveAndContinue),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: _isSaving ? null : () => _save(),
                        child: Text(_isSaving ? l10n.saving : l10n.save),
                      ),
                    ],
                  ),
                ),
              ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: CenteredContentContainer(
            maxWidth: 800,
            child: Form(
              key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photos
                PhotoGrid(
                  photoPaths: _imagePaths,
                  showDelete: true,
                  onDelete: (idx) {
                    final path = _imagePaths.removeAt(idx);
                    if (!_originalImagePaths.contains(path)) {
                      unawaited(_imageService.deleteImagePath(path));
                    }
                    setState(() {});
                  },
                  onAdd: () => _pickPhoto(context),
                ),
                const SizedBox(height: 16),

                // Name
                TextFormField(
                  key: const ValueKey('item_name_field'),
                  focusNode: _nameFocusNode,
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.itemName,
                    hintText: l10n.itemNameHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.enterItemName
                      : null,
                  autofocus: !isEditing,
                ),
                const SizedBox(height: 16),

                // Quantity
                TextFormField(
                  key: const ValueKey('item_quantity_field'),
                  controller: _quantityController,
                  decoration: InputDecoration(
                    labelText: l10n.quantity,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final quantity = int.tryParse(value ?? '');
                    return quantity == null || quantity < 0
                        ? l10n.quantityAtLeastZero
                        : null;
                  },
                ),
                const SizedBox(height: 16),

                // Location
                FormField<String>(
                  initialValue: _selectedLocationId,
                  validator: (_) => _selectedLocationId == null
                      ? l10n.selectLocationRequired
                      : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LocationSelector(
                        selectedLocationId: _selectedLocationId,
                        onLocationSelected: (id) {
                          setState(() => _selectedLocationId = id);
                          field.didChange(id);
                        },
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(left: 12, top: 4),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Frequent toggle
                SwitchListTile(
                  title: Text(l10n.isFrequent),
                  value: _isFrequent,
                  onChanged: (v) => setState(() => _isFrequent = v),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 8),

                // Expiry date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.expiryDate),
                  subtitle: Text(
                    _expiryDate != null
                        ? _expiryDate!.toDisplayDate(
                            Localizations.localeOf(context).languageCode,
                          )
                        : l10n.setExpiryDate,
                  ),
                  trailing: _expiryDate != null
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _expiryDate = null),
                        )
                      : null,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 365),
                      ),
                      lastDate: DateTime.now().add(
                        const Duration(days: 365 * 10),
                      ),
                    );
                    if (picked != null) {
                      setState(() => _expiryDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Tags
                BlocBuilder<TagBloc, TagState>(
                  builder: (context, state) {
                    if (state is TagsLoaded) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tags,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            children:
                                (List.of(state.tags)..sort(
                                      (left, right) => compareNames(
                                        leftName: left.name,
                                        leftId: left.id,
                                        rightName: right.name,
                                        rightId: right.id,
                                      ),
                                    ))
                                    .map<Widget>((tag) {
                                      return TagChip(
                                        label: tag.name,
                                        color: Color(tag.color),
                                        selected: _selectedTagIds.contains(
                                          tag.id,
                                        ),
                                        onTap: () {
                                          setState(() {
                                            if (_selectedTagIds.contains(
                                              tag.id,
                                            )) {
                                              _selectedTagIds.remove(tag.id);
                                            } else {
                                              _selectedTagIds.add(tag.id);
                                            }
                                          });
                                        },
                                      );
                                    })
                                    .followedBy([
                                      FilterChip(
                                        key: const ValueKey(
                                          'item_add_tag_button',
                                        ),
                                        avatar: const Icon(Icons.add, size: 16),
                                        label: Text(
                                          l10n.addTag,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        selected: false,
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer
                                            .withAlpha(80),
                                        side: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary.withAlpha(120),
                                        ),
                                        onSelected: (_) =>
                                            _showCreateTagDialog(),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                      ),
                                    ])
                                    .toList(),
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 16),

                // Category
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    if (state is CategoriesLoaded) {
                      final cats = state.categories;
                      final selected = cats
                          .where((c) => c.id == _selectedCategoryId)
                          .firstOrNull;
                      final path = selected != null
                          ? _buildCategoryPath(cats, selected.id)
                          : null;
                      return InkWell(
                        key: const ValueKey('item_category_selector'),
                        onTap: () => _showCategoryPicker(
                          context,
                          cats,
                          _selectedCategoryId,
                          (id) {
                            setState(() => _selectedCategoryId = id);
                          },
                        ),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.categories,
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.arrow_drop_down),
                          ),
                          child: Text(path ?? l10n.selectCategory),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 16),

                // Note
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: l10n.note,
                    hintText: l10n.noteHint,
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  void _pickPhoto(BuildContext context) {
    final imageService = context.read<ImageService>();
    showImagePickerSheet(
      context,
      onCamera: () async {
        final path = await imageService.pickImage(ImageSource.camera);
        if (!mounted) {
          if (path != null) unawaited(imageService.deleteImagePath(path));
          return;
        }
        if (path != null) {
          setState(() => _imagePaths.add(path));
        }
      },
      onGallery: () async {
        final path = await imageService.pickImage(ImageSource.gallery);
        if (!mounted) {
          if (path != null) unawaited(imageService.deleteImagePath(path));
          return;
        }
        if (path != null) {
          setState(() => _imagePaths.add(path));
        }
      },
    );
  }

  void _save({bool continueAdding = false}) {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _saveAndContinue = !isEditing && continueAdding;
    });
    final tagState = context.read<TagBloc>().state;
    final categoryState = context.read<CategoryBloc>().state;
    final tagIds = tagState is TagsLoaded
        ? _selectedTagIds
              .where((id) => tagState.tags.any((tag) => tag.id == id))
              .toList()
        : List<String>.from(_selectedTagIds);
    final categoryId =
        categoryState is CategoriesLoaded &&
            !categoryState.categories.any(
              (category) => category.id == _selectedCategoryId,
            )
        ? null
        : _selectedCategoryId;
    final name = _nameController.text.trim();
    _lastSavedName = name;
    final quantity = int.parse(_quantityController.text);
    final locationId = _selectedLocationId!;

    if (isEditing) {
      final state = context.read<ItemBloc>().state;
      if (state is ItemsLoaded) {
        final item = state.items
            .where((i) => i.id == widget.itemId)
            .firstOrNull;
        if (item != null) {
          final previousIdentity = item.identity;
          item.name = name;
          item.locationId = locationId;
          item.quantity = quantity;
          item.note = _noteController.text.isEmpty
              ? null
              : _noteController.text;
          item.tags = tagIds;
          item.expiryDate = _expiryDate;
          item.isFrequent = _isFrequent;
          item.identity = _selectedIdentity;
          item.categoryId = categoryId;
          context.read<ItemBloc>().add(
            UpdateItem(item, previousIdentity: previousIdentity),
          );
        }
      }
    } else {
      context.read<ItemBloc>().add(
        AddItem(
          id: _itemId,
          name: name,
          locationId: locationId,
          quantity: quantity,
          note: _noteController.text.isEmpty ? null : _noteController.text,
          tags: tagIds,
          expiryDate: _expiryDate,
          isFrequent: _isFrequent,
          identity: _selectedIdentity,
          categoryId: categoryId,
        ),
      );
      context.read<QuickRecordBloc>().add(SetLastUsedLocation(locationId));
    }
  }

  Future<void> _commitImagesAndClose() async {
    try {
      await ItemImageEditService(_imageRepo).commit(
        itemId: _itemId,
        originalPaths: _originalImagePaths,
        draftPaths: _imagePaths,
      );
      if (!mounted) return;
      if (_saveAndContinue) {
        final savedName = _lastSavedName;
        setState(() {
          _itemId = generateId();
          _nameController.clear();
          _noteController.clear();
          _quantityController.text = '1';
          _expiryDate = null;
          _isFrequent = false;
          _selectedTagIds = [];
          _imagePaths = [];
          _originalImagePaths = [];
          _saved = false;
          _isSaving = false;
          _saveAndContinue = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).itemSavedContinue(savedName),
            ),
          ),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _nameFocusNode.requestFocus();
        });
        return;
      }
      _saved = true;
      if (context.canPop()) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveAndContinue = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).photoSaveFailed('$error')),
        ),
      );
    }
  }

  void _showCategoryPicker(
    BuildContext context,
    List<Category> cats,
    String? current,
    ValueChanged<String?> onSelected,
  ) {
    final l10n = AppLocalizations.of(context);
    final roots = cats.where((c) => c.parentId == null).toList()
      ..sort(
        (left, right) => compareNames(
          leftName: left.name,
          leftId: left.id,
          rightName: right.name,
          rightId: right.id,
        ),
      );
    showAdaptiveSheet(
      context: context,
      title: l10n.selectCategory,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(Icons.clear),
            title: Text(l10n.uncategorized),
            selected: current == null,
            trailing: current == null
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
              onSelected(null);
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            key: const ValueKey('item_create_category_button'),
            leading: const Icon(Icons.create_new_folder_outlined),
            title: Text(l10n.createCategory),
            onTap: () async {
              final category = await _showCreateCategoryDialog(context, roots);
              if (category != null && ctx.mounted) {
                onSelected(category.id);
                Navigator.pop(ctx);
              }
            },
          ),
          const Divider(height: 1),
          ...roots.map((root) {
            final children = cats.where((c) => c.parentId == root.id).toList()
              ..sort(
                (left, right) => compareNames(
                  leftName: left.name,
                  leftId: left.id,
                  rightName: right.name,
                  rightId: right.id,
                ),
              );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: const Icon(Icons.folder, size: 20),
                  title: Text(
                    root.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  selected: root.id == current,
                  trailing: root.id == current
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    onSelected(root.id);
                    Navigator.pop(ctx);
                  },
                ),
                ...children.map(
                  (child) => ListTile(
                    contentPadding: const EdgeInsets.only(left: 56),
                    dense: true,
                    title: Text(
                      child.name,
                      style: const TextStyle(fontSize: 14),
                    ),
                    selected: child.id == current,
                    trailing: child.id == current
                        ? const Icon(Icons.check, color: Colors.green)
                        : null,
                    onTap: () {
                      onSelected(child.id);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
                const SizedBox(height: 4),
              ],
            );
          }),
        ],
      ),
    );
  }

  String? _buildCategoryPath(List<Category> cats, String id) {
    final parts = <String>[];
    final visited = <String>{};
    String? cur = id;
    while (cur != null && visited.add(cur)) {
      final c = cats.where((cc) => cc.id == cur).firstOrNull;
      if (c == null) break;
      parts.insert(0, c.name);
      cur = c.parentId;
    }
    return parts.isEmpty ? null : parts.join(' > ');
  }

  Future<void> _showCreateTagDialog() async {
    var name = '';
    var color = Colors.green.toARGB32();
    final tag = await showDialog<_NewTagDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(context).addTag),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const ValueKey('item_new_tag_name_field'),
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).tagName,
                    hintText: AppLocalizations.of(context).tagNameHint,
                  ),
                  onChanged: (value) => name = value.trim(),
                ),
                const SizedBox(height: 20),
                Text(AppLocalizations.of(context).tagColor),
                const SizedBox(height: 8),
                ColorPicker(
                  selectedColor: color,
                  onColorSelected: (value) =>
                      setDialogState(() => color = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton(
              key: const ValueKey('item_create_tag_confirm_button'),
              onPressed: () {
                if (name.isEmpty) return;
                Navigator.pop(dialogContext, _NewTagDraft(name, color));
              },
              child: Text(AppLocalizations.of(context).addTag),
            ),
          ],
        ),
      ),
    );
    if (tag == null || !mounted) return;

    try {
      final created = await context.read<TagRepository>().create(
        name: tag.name,
        color: tag.color,
      );
      if (!mounted) return;
      context.read<TagBloc>().add(LoadTags());
      setState(() => _selectedTagIds.add(created.id));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).createTagFailed('$error')),
        ),
      );
    }
  }

  Future<Category?> _showCreateCategoryDialog(
    BuildContext context,
    List<Category> roots,
  ) async {
    var name = '';
    String? parentId;
    final draft = await showDialog<_NewCategoryDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(context).createCategory),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('item_new_category_name_field'),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).categoryName,
                ),
                onChanged: (value) => name = value.trim(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                value: parentId,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).parentCategory,
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(AppLocalizations.of(context).rootCategory),
                  ),
                  ...roots.map(
                    (root) => DropdownMenuItem(
                      value: root.id,
                      child: Text(root.name),
                    ),
                  ),
                ],
                onChanged: (value) => setDialogState(() => parentId = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton(
              key: const ValueKey('item_create_category_confirm_button'),
              onPressed: () {
                if (name.isEmpty) return;
                Navigator.pop(dialogContext, _NewCategoryDraft(name, parentId));
              },
              child: Text(AppLocalizations.of(context).createCategory),
            ),
          ],
        ),
      ),
    );
    if (draft == null || !context.mounted) return null;
    try {
      final created = await context.read<CategoryRepository>().create(
        name: draft.name,
        parentId: draft.parentId,
      );
      if (!context.mounted) return null;
      context.read<CategoryBloc>().add(LoadCategories());
      return created;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).createCategoryFailed('$error'),
            ),
          ),
        );
      }
      return null;
    }
  }
}

class _NewTagDraft {
  const _NewTagDraft(this.name, this.color);

  final String name;
  final int color;
}

class _NewCategoryDraft {
  const _NewCategoryDraft(this.name, this.parentId);

  final String name;
  final String? parentId;
}

class _LocationSelector extends StatelessWidget {
  final String? selectedLocationId;
  final ValueChanged<String> onLocationSelected;

  const _LocationSelector({
    required this.selectedLocationId,
    required this.onLocationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SpaceBloc, SpaceState>(
      builder: (context, spaceState) {
        if (spaceState is SpacesLoaded) {
          return BlocBuilder<LocationBloc, LocationState>(
            builder: (context, locState) {
              if (locState is LocationsLoaded) {
                final selectedLoc = locState.locations
                    .where((l) => l.id == selectedLocationId)
                    .firstOrNull;

                return InkWell(
                  key: const ValueKey('item_location_selector'),
                  onTap: () => _showLocationPicker(
                    context,
                    spaceState.spaces,
                    locState.locations,
                    selectedLocationId,
                    onLocationSelected,
                  ),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).locations,
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      selectedLoc != null
                          ? _buildPath(locState.locations, selectedLoc.id)
                          : AppLocalizations.of(context).selectLocation,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  String _buildPath(List<Location> locations, String locId) =>
      locations.where((location) => location.id == locId).firstOrNull?.name ??
      '';

  void _showLocationPicker(
    BuildContext context,
    List<Space> spaces,
    List<Location> locations,
    String? currentId,
    ValueChanged<String> onSelected,
  ) {
    final l10n = AppLocalizations.of(context);
    showAdaptiveSheet(
      context: context,
      title: l10n.selectLocation,
      isScrollControlled: true,
      builder: (ctx) {
        Widget buildList(ScrollController? scrollController) => ListView(
          controller: scrollController,
          shrinkWrap: scrollController == null,
          children:
              (List.of(spaces)..sort(
                    (left, right) => compareNames(
                      leftName: left.name,
                      leftId: left.id,
                      rightName: right.name,
                      rightId: right.id,
                    ),
                  ))
                  .map((space) {
                    final spaceLocs =
                        locations.where((l) => l.spaceId == space.id).toList()
                          ..sort(
                            (left, right) => compareNames(
                              leftName: left.name,
                              leftId: left.id,
                              rightName: right.name,
                              rightId: right.id,
                            ),
                          );
                    if (spaceLocs.isEmpty) {
                      return ExpansionTile(
                        leading: Icon(
                          IconPicker.iconForCodePoint(space.icon),
                          color: Color(space.color),
                        ),
                        title: Text(space.name),
                        initiallyExpanded: true,
                        children: [
                          ListTile(
                            enabled: false,
                            title: Text(l10n.noLocationsInSpace),
                          ),
                        ],
                      );
                    }
                    return ExpansionTile(
                      leading: Icon(
                        IconPicker.iconForCodePoint(space.icon),
                        color: Color(space.color),
                      ),
                      title: Text(space.name),
                      initiallyExpanded: true,
                      children: spaceLocs
                          .map(
                            (location) => ListTile(
                              key: ValueKey(
                                'location_picker_option_${location.id}',
                              ),
                              title: Text(location.name),
                              trailing: location.id == currentId
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : null,
                              onTap: () {
                                onSelected(location.id);
                                Navigator.pop(ctx);
                              },
                            ),
                          )
                          .toList(),
                    );
                  })
                  .toList(),
        );

        if (ctx.isWideLayout) {
          return buildList(null);
        }
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (ctx, scrollController) => buildList(scrollController),
        );
      },
    );
  }
}
