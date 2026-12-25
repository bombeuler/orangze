import 'package:flutter/material.dart';

import '../../../core/utils/storage_paths.dart';
import '../../../l10n/l10n.dart';
import 'adaptive_sheet.dart';

Future<void> showImagePickerSheet(
  BuildContext context, {
  required VoidCallback onCamera,
  required VoidCallback onGallery,
  bool? showCamera,
}) {
  final allowCamera = showCamera ?? !isDesktopPlatform;
  return showAdaptiveSheet(
    context: context,
    title: AppLocalizations.of(context).photo,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (allowCamera)
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(AppLocalizations.of(context).takePhoto),
                onTap: () {
                  Navigator.pop(ctx);
                  onCamera();
                },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context).chooseFromGallery),
              onTap: () {
                Navigator.pop(ctx);
                onGallery();
              },
            ),
          ],
        ),
      ),
    ),
  );
}
