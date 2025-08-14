import 'dart:io';
import 'package:path_provider/path_provider.dart';

class StorageService {
  static const _entriesFileName = 'entries.json';
  static const _imagesDirName = 'images';

  Future<File> _getEntriesFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_entriesFileName');
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString('[]');
    }
    return file;
  }

  Future<String> readEntriesJson() async {
    final file = await _getEntriesFile();
    return file.readAsString();
  }

  Future<void> writeEntriesJson(String json) async {
    final file = await _getEntriesFile();
    await file.writeAsString(json);
  }

  Future<String> saveImage(File image) async {
    final dir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${dir.path}/$_imagesDirName');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    final fileName = DateTime.now().millisecondsSinceEpoch.toString() + '_' + image.path.split('/').last;
    final newPath = '${imagesDir.path}/$fileName';
    final newFile = await image.copy(newPath);
    return newFile.path;
  }
}