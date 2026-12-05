import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum PhotoPickStatus { picked, cancelled, denied, failed }

class PhotoPickResult {
  const PhotoPickResult(this.status, {this.path});

  const PhotoPickResult.picked(String path)
      : this(PhotoPickStatus.picked, path: path);

  const PhotoPickResult.cancelled() : this(PhotoPickStatus.cancelled);

  const PhotoPickResult.denied() : this(PhotoPickStatus.denied);

  const PhotoPickResult.failed() : this(PhotoPickStatus.failed);

  final PhotoPickStatus status;
  final String? path;
}

typedef DocumentsDirectoryProvider = Future<Directory> Function();

class PhotoStorage {
  PhotoStorage({
    ImagePicker? picker,
    DocumentsDirectoryProvider? documentsDirectory,
    DateTime Function()? clock,
  })  : _picker = picker ?? ImagePicker(),
        _documentsDirectory =
            documentsDirectory ?? getApplicationDocumentsDirectory,
        _clock = clock ?? DateTime.now;

  final ImagePicker _picker;
  final DocumentsDirectoryProvider _documentsDirectory;
  final DateTime Function() _clock;

  Future<PhotoPickResult> pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return const PhotoPickResult.cancelled();

      final sourceFile = File(picked.path);
      if (!await sourceFile.exists()) return const PhotoPickResult.failed();

      final documents = await _documentsDirectory();
      final folder = Directory(p.join(documents.path, 'photos'));
      await folder.create(recursive: true);
      final extension = p.extension(picked.path).toLowerCase();
      final fileName =
          'foto-${_clock().microsecondsSinceEpoch}${extension.isEmpty ? '.jpg' : extension}';
      final saved = await sourceFile.copy(p.join(folder.path, fileName));
      return PhotoPickResult.picked(saved.path);
    } on PlatformException catch (error) {
      if (error.code.toLowerCase().contains('denied')) {
        return const PhotoPickResult.denied();
      }
      return const PhotoPickResult.failed();
    } catch (_) {
      return const PhotoPickResult.failed();
    }
  }

  Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static File? existingFile(String? path) {
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    return file.existsSync() ? file : null;
  }

  static bool fileExists(String? path) => existingFile(path) != null;
}
