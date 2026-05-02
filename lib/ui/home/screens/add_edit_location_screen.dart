import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_event.dart';
import '../../../bloc/location/location_state.dart';
import '../../../data/models/location.dart';
import '../../../data/services/image_service.dart';
import '../../../data/services/image_service.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/color_picker.dart';
import '../../common/widgets/icon_picker.dart';
import '../../common/widgets/image_picker_sheet.dart';

class AddEditLocationScreen extends StatefulWidget {
  final String spaceId;
  final String? locationId;

  const AddEditLocationScreen({
    super.key,
    required this.spaceId,
    this.locationId,
  });

  @override
  State<AddEditLocationScreen> createState() => _AddEditLocationScreenState();
}

class _AddEditLocationScreenState extends State<AddEditLocationScreen> {
  late final TextEditingController _nameController;
  int? _selectedIcon;
  int? _selectedColor;
  String? _photoPath;
  bool get isEditing => widget.locationId != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();

    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<LocationBloc>().state;
        if (state is LocationsLoaded) {
          final loc = state.locations
              .where((l) => l.id == widget.locationId)
              .firstOrNull;
          if (loc != null) {
            _nameController.text = loc.name;
            setState(() {
              _selectedIcon = loc.icon;
              _selectedColor = loc.color;
              _photoPath = loc.photoPath;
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
        title: Text(isEditing ? l10n.editLocation : l10n.addLocation),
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
            // Photo
            if (_photoPath != null) ...[
              Align(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_photoPath!),
                        width: 200,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _photoPath = null),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Photo button
            OutlinedButton.icon(
              onPressed: () => _pickPhoto(context),
              icon: Icon(_photoPath != null ? Icons.swap_horiz : Icons.add_a_photo),
              label: Text(_photoPath != null ? l10n.removePhoto : l10n.photo),
            ),

            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.locationName,
                hintText: l10n.locationNameHint,
                border: const OutlineInputBorder(),
              ),
              autofocus: !isEditing,
            ),
            const SizedBox(height: 24),
            Text(l10n.selectIcon, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            IconPicker(
              selectedIcon: _selectedIcon,
              onIconSelected: (icon) => setState(() => _selectedIcon = icon),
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

  void _pickPhoto(BuildContext context) {
    if (_photoPath != null) {
      setState(() => _photoPath = null);
      return;
    }
    final imageService = context.read<ImageService>();
    showImagePickerSheet(
      context,
      onCamera: () async {
        final path = await imageService.pickAndSaveLocationPhoto();
        if (path != null) {
          setState(() => _photoPath = path);
        }
      },
      onGallery: () async {
        final path = await imageService.pickLocationPhotoFromGallery();
        if (path != null) {
          setState(() => _photoPath = path);
        }
      },
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    if (isEditing) {
      final state = context.read<LocationBloc>().state;
      if (state is LocationsLoaded) {
        final loc = state.locations
            .where((l) => l.id == widget.locationId)
            .firstOrNull;
        if (loc != null) {
          loc.name = name;
          loc.icon = _selectedIcon;
          loc.color = _selectedColor;
          loc.photoPath = _photoPath;
          context.read<LocationBloc>().add(UpdateLocation(loc));
        }
      }
    } else {
      context.read<LocationBloc>().add(
            AddLocation(
              name: name,
              spaceId: widget.spaceId,
              icon: _selectedIcon,
              color: _selectedColor,
              photoPath: _photoPath,
            ),
          );
    }

    if (context.canPop()) context.pop();
  }
}
