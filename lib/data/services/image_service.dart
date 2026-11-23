import 'package:image_picker/image_picker.dart';
import '../../core/utils/image_utils.dart';
import '../../core/utils/id_generator.dart';
import '../models/item_image.dart';
import '../repositories/item_image_repository.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();
  final ItemImageRepository _imageRepo = ItemImageRepository();

  Future<ItemImage?> pickAndSaveImage(String itemId) async {
    final xfile = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (xfile == null) return null;

    final savedPath = await saveImageToAppDir(xfile.path);

    final image = ItemImage(
      id: generateId(),
      itemId: itemId,
      filePath: savedPath,
      sortOrder: _imageRepo.getByItemId(itemId).length,
    );

    await _imageRepo.save(image);
    return image;
  }

  Future<ItemImage?> pickFromGallery(String itemId) async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (xfile == null) return null;

    final savedPath = await saveImageToAppDir(xfile.path);

    final image = ItemImage(
      id: generateId(),
      itemId: itemId,
      filePath: savedPath,
      sortOrder: _imageRepo.getByItemId(itemId).length,
    );

    await _imageRepo.save(image);
    return image;
  }

  Future<String?> pickAndSaveLocationPhoto() async {
    final xfile = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (xfile == null) return null;

    return saveImageToAppDir(xfile.path);
  }

  Future<String?> pickLocationPhotoFromGallery() async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (xfile == null) return null;

    return saveImageToAppDir(xfile.path);
  }

  Future<String?> pickIdentityAvatar() async {
    return pickImage(ImageSource.gallery);
  }

  Future<String?> pickImage(ImageSource source) async {
    final xfile = await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (xfile == null) return null;
    return saveImageToAppDir(xfile.path);
  }

  Future<void> deleteImagePath(String? path) async {
    if (path != null) await deleteImageFile(path);
  }

  Future<void> deleteImage(ItemImage image) async {
    await deleteImageFile(image.filePath);
    await _imageRepo.delete(image.id);
  }

  Future<void> deleteImagesByItemId(String itemId) async {
    final images = _imageRepo.getByItemId(itemId);
    for (final image in images) {
      await deleteImageFile(image.filePath);
    }
    await _imageRepo.deleteByItemId(itemId);
  }
}
