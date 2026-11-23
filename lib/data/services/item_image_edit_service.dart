import 'dart:io';

import '../../core/utils/id_generator.dart';
import '../../core/utils/image_utils.dart';
import '../models/item_image.dart';
import '../repositories/item_image_repository.dart';

class ItemImageEditService {
  ItemImageEditService(this._repository);

  final ItemImageRepository _repository;

  Future<void> commit({
    required String itemId,
    required List<String> originalPaths,
    required List<String> draftPaths,
  }) async {
    final originalImages = _repository.getByItemId(itemId);
    final originalByPath = {
      for (final image in originalImages) image.filePath: image,
    };
    final originalSortOrders = {
      for (final image in originalImages) image.id: image.sortOrder,
    };
    final newImages = <ItemImage>[];
    final removedImages = <ItemImage>[];
    try {
      for (var index = 0; index < draftPaths.length; index++) {
        final path = draftPaths[index];
        final existing = originalByPath[path];
        if (existing != null) {
          existing.sortOrder = index;
          await _repository.save(existing);
        } else {
          final image = ItemImage(
            id: generateId(),
            itemId: itemId,
            filePath: path,
            sortOrder: index,
          );
          await _repository.save(image);
          newImages.add(image);
        }
      }
      for (final image in originalImages) {
        if (!draftPaths.contains(image.filePath)) {
          await _repository.delete(image.id);
          removedImages.add(image);
        }
      }
    } catch (_) {
      for (final image in newImages) {
        await _repository.delete(image.id);
        await deleteImageFile(image.filePath);
      }
      for (final image in originalImages) {
        image.sortOrder = originalSortOrders[image.id]!;
        await _repository.save(image);
      }
      rethrow;
    }
    for (final image in removedImages) {
      try {
        await deleteImageFile(image.filePath);
      } on FileSystemException {
        // Metadata is already committed; leave an orphaned file for later cleanup.
      }
    }
  }

  Future<void> discardNewPaths(
    Iterable<String> originalPaths,
    Iterable<String> draftPaths,
  ) async {
    final original = originalPaths.toSet();
    for (final path in draftPaths) {
      if (!original.contains(path)) await deleteImageFile(path);
    }
  }
}
