import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_event.dart';
import '../../../bloc/space/space_state.dart';
import '../../../data/services/image_service.dart';
import '../../../../core/utils/image_utils.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/color_picker.dart';
import '../../common/widgets/icon_picker.dart';
import '../../common/widgets/image_picker_sheet.dart';
import '../../common/widgets/responsive_layout.dart';

class AddEditSpaceScreen extends StatefulWidget {
  final String? spaceId;

  const AddEditSpaceScreen({super.key, this.spaceId});

  @override
  State<AddEditSpaceScreen> createState() => _AddEditSpaceScreenState();
}

class _AddEditSpaceScreenState extends State<AddEditSpaceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  int _selectedIcon = Icons.home.codePoint;
  int _selectedColor = 0xFF4CAF50; // green default
  String? _photoPath;
  String? _originalPhotoPath;
  String? _newPhotoPath;
  bool _saved = false;
  bool _isSaving = false;
  bool get isEditing => widget.spaceId != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();

    if (isEditing) {
      // Load existing space data
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<SpaceBloc>().state;
        if (state is SpacesLoaded) {
          final space = state.spaces
              .where((s) => s.id == widget.spaceId)
              .firstOrNull;
          if (space != null) {
            _nameController.text = space.name;
            setState(() {
              _selectedIcon = space.icon;
              _selectedColor = space.color;
              _photoPath = space.photoPath;
              _originalPhotoPath = space.photoPath;
            });
          }
        }
      });
    }
  }

  @override
  void dispose() {
    if (!_saved && _newPhotoPath != null) {
      deleteImageFile(_newPhotoPath!);
    }
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<SpaceBloc, SpaceState>(
      listener: (context, state) {
        if (state is SpaceSaved) {
          _saved = true;
          if (_originalPhotoPath != null && _originalPhotoPath != _photoPath) {
            deleteImageFile(_originalPhotoPath!);
          }
          if (context.canPop()) context.pop();
        } else if (state is SpaceError && _isSaving) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? l10n.editSpace : l10n.addSpace),
          actions: [
            TextButton(
              key: const ValueKey('space_save_button'),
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
                            onTap: () async {
                              setState(() => _photoPath = null);
                            },
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                OutlinedButton.icon(
                  onPressed: _pickPhoto,
                  icon: Icon(
                    _photoPath != null ? Icons.swap_horiz : Icons.add_a_photo,
                  ),
                  label: Text(
                    _photoPath != null ? l10n.removePhoto : l10n.photo,
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  key: const ValueKey('space_name_field'),
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.spaceName,
                    hintText: l10n.spaceNameHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.enterSpaceName
                      : null,
                  autofocus: !isEditing,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.selectIcon,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                IconPicker(
                  selectedIcon: _selectedIcon,
                  onIconSelected: (icon) =>
                      setState(() => _selectedIcon = icon),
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
        ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    if (_photoPath != null) {
      final path = _photoPath;
      setState(() => _photoPath = null);
      if (path != null && path == _newPhotoPath) {
        await deleteImageFile(path);
        _newPhotoPath = null;
      }
      return;
    }
    final imageService = context.read<ImageService>();
    showImagePickerSheet(
      context,
      onCamera: () async {
        final path = await imageService.pickAndSaveLocationPhoto();
        if (path != null) {
          setState(() {
            _photoPath = path;
            _newPhotoPath = path;
          });
        }
      },
      onGallery: () async {
        final path = await imageService.pickLocationPhotoFromGallery();
        if (path != null) {
          setState(() {
            _photoPath = path;
            _newPhotoPath = path;
          });
        }
      },
    );
  }

  void _save() {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final name = _nameController.text.trim();

    if (isEditing) {
      final state = context.read<SpaceBloc>().state;
      if (state is SpacesLoaded) {
        final space = state.spaces
            .where((s) => s.id == widget.spaceId)
            .firstOrNull;
        if (space != null) {
          space.name = name;
          space.icon = _selectedIcon;
          space.color = _selectedColor;
          space.photoPath = _photoPath;
          context.read<SpaceBloc>().add(UpdateSpace(space));
        }
      }
    } else {
      context.read<SpaceBloc>().add(
        AddSpace(name, _selectedIcon, _selectedColor, _photoPath),
      );
    }
  }
}
