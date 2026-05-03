import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_event.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../bloc/quick_record/quick_record_bloc.dart';
import '../../../bloc/quick_record/quick_record_event.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../data/models/item.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/models/tag.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../data/services/image_service.dart';
import '../../../../data/repositories/item_image_repository.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/photo_grid.dart';
import '../../common/widgets/tag_chip.dart';
import '../../common/widgets/image_picker_sheet.dart';

class AddEditItemScreen extends StatefulWidget {
  final String? itemId;
  final String? locationId;

  const AddEditItemScreen({super.key, this.itemId, this.locationId});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  final TextEditingController _quantityController =
      TextEditingController(text: '1');

  bool _isFrequent = false;
  DateTime? _expiryDate;
  List<String> _selectedTagIds = [];
  String? _selectedLocationId;
  String? _selectedIdentity;
  List<String> _imagePaths = [];
  late String _itemId; // Pre-generated for new items so photos can link to it

  bool get isEditing => widget.itemId != null;

  @override
  void initState() {
    super.initState();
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
            });
          }
        }
        // Load existing photos
        final imageRepo = ItemImageRepository();
        final existingImages = imageRepo.getByItemId(widget.itemId!);
        if (existingImages.isNotEmpty) {
          setState(() {
            _imagePaths = existingImages.map((img) => img.filePath).toList();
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
        if (settings is SettingsLoaded && settings.settings.activeIdentity != null) {
          setState(() {
            _selectedIdentity = settings.settings.activeIdentity;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editItem : l10n.addItem),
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
            // Photos
            PhotoGrid(
              photoPaths: _imagePaths,
              showDelete: true,
              onDelete: (idx) {
                final path = _imagePaths[idx];
                // Delete from ItemImage repo and disk
                final imageRepo = ItemImageRepository();
                final images = imageRepo.getByItemId(_itemId);
                final target = images.where((img) => img.filePath == path).firstOrNull;
                if (target != null) {
                  imageRepo.delete(target.id);
                  try { File(target.filePath).deleteSync(); } catch (_) {}
                }
                setState(() => _imagePaths.removeAt(idx));
              },
              onAdd: () => _pickPhoto(context),
            ),
            const SizedBox(height: 16),

            // Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.itemName,
                hintText: l10n.itemNameHint,
                border: const OutlineInputBorder(),
              ),
              autofocus: !isEditing,
            ),
            const SizedBox(height: 16),

            // Quantity
            TextField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: l10n.quantity,
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Location
            _LocationSelector(
              selectedLocationId: _selectedLocationId,
              onLocationSelected: (id) =>
                  setState(() => _selectedLocationId = id),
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
                    ? _expiryDate!
                        .toDisplayDate(Localizations.localeOf(context).languageCode)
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
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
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
                      Text(l10n.tags,
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Wrap(
                        children: state.tags.map((tag) {
                          return TagChip(
                            label: tag.name,
                            color: Color(tag.color),
                            selected: _selectedTagIds.contains(tag.id),
                            onTap: () {
                              setState(() {
                                if (_selectedTagIds.contains(tag.id)) {
                                  _selectedTagIds.remove(tag.id);
                                } else {
                                  _selectedTagIds.add(tag.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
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
    );
  }

  void _pickPhoto(BuildContext context) {
    final imageService = context.read<ImageService>();
    showImagePickerSheet(
      context,
      onCamera: () async {
        final image = await imageService.pickAndSaveImage(_itemId);
        if (image != null) {
          setState(() => _imagePaths.add(image.filePath));
        }
      },
      onGallery: () async {
        final image = await imageService.pickFromGallery(_itemId);
        if (image != null) {
          setState(() => _imagePaths.add(image.filePath));
        }
      },
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    final locationId = _selectedLocationId;

    if (locationId == null) return;

    if (isEditing) {
      final state = context.read<ItemBloc>().state;
      if (state is ItemsLoaded) {
        final item = state.items
            .where((i) => i.id == widget.itemId)
            .firstOrNull;
        if (item != null) {
          item.name = name;
          item.locationId = locationId;
          item.quantity = quantity;
          item.note = _noteController.text.isEmpty ? null : _noteController.text;
          item.tags = _selectedTagIds;
          item.expiryDate = _expiryDate;
          item.isFrequent = _isFrequent;
          item.identity = _selectedIdentity;
          context.read<ItemBloc>().add(UpdateItem(item));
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
              tags: _selectedTagIds,
              expiryDate: _expiryDate,
              isFrequent: _isFrequent,
              identity: _selectedIdentity,
            ),
          );
      context.read<QuickRecordBloc>().add(SetLastUsedLocation(locationId));
    }

    if (context.canPop()) context.pop();
  }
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
    final l10n = AppLocalizations.of(context);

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
                  onTap: () => _showLocationPicker(context, spaceState.spaces,
                      locState.locations, selectedLocationId, onLocationSelected),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      selectedLoc != null ? _buildPath(locState.locations, selectedLoc.id) : 'Select location',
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

  String _buildPath(List<Location> locations, String locId) {
    final parts = <String>[];
    String? current = locId;
    while (current != null) {
      final loc = locations.where((l) => l.id == current).firstOrNull;
      if (loc == null) break;
      parts.insert(0, loc.name);
      current = loc.parentId;
    }
    return parts.join(' > ');
  }

  void _showLocationPicker(
    BuildContext context,
    List<Space> spaces,
    List<Location> locations,
    String? currentId,
    ValueChanged<String> onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scrollController) => ListView(
          controller: scrollController,
          children: spaces.map((space) {
            final spaceLocs = locations
                .where((l) => l.spaceId == space.id)
                .toList();
            return ExpansionTile(
              leading: Icon(
                IconData(space.icon, fontFamily: 'MaterialIcons'),
                color: Color(space.color),
              ),
              title: Text(space.name),
              initiallyExpanded: true,
              children: spaceLocs
                  .where((l) => locations.where((c) => c.parentId == l.id).isEmpty)
                  .isEmpty
                  ? [
                      ListTile(
                        title: Text('(root)'),
                        onTap: () {
                          onSelected(spaceLocs.first.id);
                          Navigator.pop(ctx);
                        },
                      ),
                    ]
                  : _buildLocationList(
                      spaceLocs.where((l) => l.parentId == null).toList(),
                      spaceLocs,
                      currentId,
                      onSelected,
                      0,
                      ctx,
                    ),
            );
          }).toList(),
        ),
      ),
    );
  }

  List<Widget> _buildLocationList(
    List<Location> nodes,
    List<Location> allLocations,
    String? currentId,
    ValueChanged<String> onSelected,
    int depth,
    BuildContext dialogContext,
  ) {
    return nodes.map((loc) {
      final children = allLocations.where((l) => l.parentId == loc.id).toList();
      final isSelected = loc.id == currentId;
      return Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.only(left: 16.0 + depth * 24),
            title: Text(loc.name,
                style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
            onTap: () {
              onSelected(loc.id);
              Navigator.pop(dialogContext);
            },
          ),
          if (children.isNotEmpty)
            ..._buildLocationList(
                children, allLocations, currentId, onSelected, depth + 1, dialogContext),
        ],
      );
    }).toList();
  }
}
