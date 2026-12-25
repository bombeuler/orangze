import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_event.dart';
import '../../../bloc/location/location_state.dart';
import '../../../data/services/image_service.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/color_picker.dart';
import '../../common/widgets/icon_picker.dart';
import '../../common/widgets/image_picker_sheet.dart';
import '../../common/widgets/responsive_layout.dart';

class AddEditLocationScreen extends StatefulWidget {
  const AddEditLocationScreen({
    super.key,
    required this.spaceId,
    this.locationId,
  });

  final String spaceId;
  final String? locationId;

  @override
  State<AddEditLocationScreen> createState() => _AddEditLocationScreenState();
}

class _AddEditLocationScreenState extends State<AddEditLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final ImageService _imageService;
  int? _selectedIcon;
  int? _selectedColor;
  String? _photoPath;
  String? _originalPhotoPath;
  String? _newPhotoPath;
  bool _saved = false;
  bool _isSaving = false;

  bool get _isEditing => widget.locationId != null;

  @override
  void initState() {
    super.initState();
    _imageService = context.read<ImageService>();
    if (!_isEditing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<LocationBloc>().state;
      if (state is! LocationsLoaded) return;
      final location = state.locations
          .where((value) => value.id == widget.locationId)
          .firstOrNull;
      if (location == null || !mounted) return;
      setState(() {
        _nameController.text = location.name;
        _selectedIcon = location.icon;
        _selectedColor = location.color;
        _photoPath = location.photoPath;
        _originalPhotoPath = location.photoPath;
      });
    });
  }

  @override
  void dispose() {
    if (!_saved && _newPhotoPath != null) {
      _imageService.deleteImagePath(_newPhotoPath);
    }
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<LocationBloc, LocationState>(
      listener: (context, state) {
        if (state is LocationSaved) {
          _saved = true;
          if (_originalPhotoPath != _photoPath) {
            _imageService.deleteImagePath(_originalPhotoPath);
          }
          context.pop();
        } else if (state is LocationError && _isSaving) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? l10n.editLocation : l10n.addLocation),
          actions: [
            TextButton(
              key: const ValueKey('location_save_button'),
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
                Center(child: _buildPhotoPicker(context, l10n)),
                const SizedBox(height: 20),
                TextFormField(
                  key: const ValueKey('location_name_field'),
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.locationName,
                    hintText: l10n.locationNameHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.enterLocationName
                      : null,
                  autofocus: !_isEditing,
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

  Widget _buildPhotoPicker(BuildContext context, AppLocalizations l10n) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _photoPath == null
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                      ),
                      child: const Icon(Icons.add_a_photo_outlined, size: 40),
                    )
                  : Image.file(
                      File(_photoPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: Icon(
              _photoPath == null ? Icons.add_a_photo : Icons.swap_horiz,
            ),
            label: Text(_photoPath == null ? l10n.photo : l10n.removePhoto),
          ),
        ],
      );

  Future<void> _pickPhoto() async {
    if (_photoPath != null) {
      final path = _photoPath;
      setState(() => _photoPath = null);
      if (path == _newPhotoPath) {
        await _imageService.deleteImagePath(path);
        _newPhotoPath = null;
      }
      return;
    }
    if (!mounted) return;
    showImagePickerSheet(
      context,
      onCamera: () => _selectPhoto(ImageSource.camera),
      onGallery: () => _selectPhoto(ImageSource.gallery),
      showCamera: !Platform.isLinux,
    );
  }

  Future<void> _selectPhoto(ImageSource source) async {
    try {
      final path = await _imageService.pickImage(source);
      if (path == null || !mounted) return;
      if (_newPhotoPath != null && _newPhotoPath != path) {
        await _imageService.deleteImagePath(_newPhotoPath);
      }
      setState(() {
        _photoPath = path;
        _newPhotoPath = path;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).cameraOrLibraryUnavailable,
          ),
        ),
      );
    }
  }

  void _save() {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final name = _nameController.text.trim();
    if (_isEditing) {
      context.read<LocationBloc>().add(
        UpdateLocation(
          id: widget.locationId!,
          name: name,
          icon: _selectedIcon,
          color: _selectedColor,
          photoPath: _photoPath,
        ),
      );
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
  }
}
