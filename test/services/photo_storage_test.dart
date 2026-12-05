import 'dart:io';

import 'package:antrean_servis/services/photo_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _FakeImagePicker extends ImagePicker {
  _FakeImagePicker({this.file, this.error});

  final XFile? file;
  final PlatformException? error;
  ImageSource? source;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    this.source = source;
    if (error != null) throw error!;
    return file;
  }
}

void main() {
  late Directory sourceDirectory;
  late Directory documentsDirectory;

  setUp(() {
    sourceDirectory = Directory.systemTemp.createTempSync('photo_source');
    documentsDirectory = Directory.systemTemp.createTempSync('photo_documents');
  });

  tearDown(() {
    if (sourceDirectory.existsSync()) {
      sourceDirectory.deleteSync(recursive: true);
    }
    if (documentsDirectory.existsSync()) {
      documentsDirectory.deleteSync(recursive: true);
    }
  });

  File createSourceFile() {
    return File('${sourceDirectory.path}/IMG_001.jpg')
      ..writeAsBytesSync(<int>[1, 2, 3, 4]);
  }

  PhotoStorage createStorage(_FakeImagePicker picker) {
    return PhotoStorage(
      picker: picker,
      documentsDirectory: () async => documentsDirectory,
      clock: () => DateTime(2026, 12, 2, 10, 30),
    );
  }

  test('menyalin file pilihan ke folder photos dokumen aplikasi', () async {
    final source = createSourceFile();
    final picker = _FakeImagePicker(file: XFile(source.path));
    final storage = createStorage(picker);

    final result = await storage.pick(ImageSource.camera);

    expect(result.status, PhotoPickStatus.picked);
    expect(picker.source, ImageSource.camera);
    expect(result.path, isNotNull);
    expect(result.path, endsWith('.jpg'));
    expect(result.path,
        contains('${Platform.pathSeparator}photos${Platform.pathSeparator}'));
    expect(File(result.path!).readAsBytesSync(), <int>[1, 2, 3, 4]);
    expect(PhotoStorage.fileExists(result.path), isTrue);
  });

  test('picker batal tidak membuat file atau error', () async {
    final storage = createStorage(_FakeImagePicker());

    final result = await storage.pick(ImageSource.gallery);

    expect(result.status, PhotoPickStatus.cancelled);
    expect(result.path, isNull);
  });

  test('izin ditolak dikenali dari PlatformException', () async {
    final storage = createStorage(
      _FakeImagePicker(
        error: PlatformException(code: 'camera_access_denied'),
      ),
    );

    final result = await storage.pick(ImageSource.camera);

    expect(result.status, PhotoPickStatus.denied);
  });

  test('file sumber hilang menghasilkan failed', () async {
    final storage = createStorage(
      _FakeImagePicker(
        file: XFile('${sourceDirectory.path}/tidak-ada.jpg'),
      ),
    );

    final result = await storage.pick(ImageSource.gallery);

    expect(result.status, PhotoPickStatus.failed);
  });

  test('existingFile hanya mengembalikan file yang benar-benar ada', () {
    final source = createSourceFile();

    expect(PhotoStorage.existingFile(source.path)?.path, source.path);
    expect(PhotoStorage.existingFile(null), isNull);
    expect(PhotoStorage.existingFile(''), isNull);
    expect(
      PhotoStorage.existingFile('${sourceDirectory.path}/hilang.jpg'),
      isNull,
    );
  });

  test('delete menghapus file yang ada dan aman untuk path kosong', () async {
    final source = createSourceFile();
    final storage = createStorage(_FakeImagePicker(file: XFile(source.path)));
    final result = await storage.pick(ImageSource.camera);

    await storage.delete(result.path);

    expect(File(result.path!).existsSync(), isFalse);
    expect(() => storage.delete(null), returnsNormally);
  });
}
