import 'dart:io';
import 'package:path/path.dart' as p;
import '../constants/hive_constants.dart';
import 'id_generator.dart';
import 'storage_paths.dart';

Future<String> getImageDirectoryPath() async {
  final appDir = await resolveAppStorageDirectory();
  final imageDir = Directory(p.join(appDir.path, kImageDirName));
  if (!await imageDir.exists()) {
    await imageDir.create(recursive: true);
  }
  return imageDir.path;
}

Future<String> saveImageToAppDir(String sourcePath) async {
  final imageDirPath = await getImageDirectoryPath();
  final ext = p.extension(sourcePath);
  final fileName = '${generateId()}$ext';
  final destPath = p.join(imageDirPath, fileName);
  await File(sourcePath).copy(destPath);
  return destPath;
}

Future<void> deleteImageFile(String filePath) async {
  final file = File(filePath);
  if (await file.exists()) {
    await file.delete();
  }
}

Future<List<File>> listAllImageFiles() async {
  final imageDirPath = await getImageDirectoryPath();
  final dir = Directory(imageDirPath);
  if (!await dir.exists()) return [];
  return dir.listSync().whereType<File>().toList();
}
