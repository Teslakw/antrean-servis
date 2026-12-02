import 'dart:async';
import 'dart:io';

import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:antrean_servis/screens/service_detail_screen.dart';
import 'package:antrean_servis/screens/service_form_screen.dart';
import 'package:antrean_servis/services/photo_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _FakePhotoStorage extends PhotoStorage {
  PhotoPickResult result = const PhotoPickResult.cancelled();
  ImageSource? lastSource;
  final List<String> deleted = [];

  @override
  Future<PhotoPickResult> pick(ImageSource source) async {
    lastSource = source;
    return result;
  }

  @override
  Future<void> delete(String? path) async {
    deleted.add(path ?? '');
    await super.delete(path);
  }
}

class _CountingRepository extends InMemoryServiceRepository {
  int insertCalls = 0;
  ServiceDraft? lastDraft;
  Completer<void>? gate;
  bool failNextInsert = false;

  @override
  Future<Service> insert(ServiceDraft draft) async {
    insertCalls++;
    lastDraft = draft;
    final pending = gate;
    if (pending != null) {
      await pending.future;
    }
    if (failNextInsert) {
      failNextInsert = false;
      throw StateError('gagal simpan');
    }
    return super.insert(draft);
  }
}

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    tempDirectory = Directory.systemTemp.createTempSync('service_form_photo');
  });

  tearDown(() {
    if (tempDirectory.existsSync()) {
      tempDirectory.deleteSync(recursive: true);
    }
  });

  File createPhotoFixture() {
    final source = File('assets/images/device-laptop.jpg');
    final target = File('${tempDirectory.path}/foto-uji.jpg');
    source.copySync(target.path);
    return target;
  }

  Future<ServiceProvider> pumpForm(
    WidgetTester tester, {
    ServiceRepository? repository,
    PhotoStorage? photoStorage,
    Size size = const Size(420, 1600),
    double textScale = 1,
    bool push = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ServiceProvider(
      repository ?? InMemoryServiceRepository(),
    );
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            );
          },
          home: push
              ? Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => ServiceFormScreen(
                              photoStorage: photoStorage,
                            ),
                          ),
                        ),
                        child: const Text('Buka form'),
                      ),
                    ),
                  ),
                )
              : ServiceFormScreen(photoStorage: photoStorage),
        ),
      ),
    );
    await tester.pumpAndSettle();

    if (push) {
      await tester.tap(find.text('Buka form'));
      await tester.pumpAndSettle();
    }
    return provider;
  }

  Future<void> enterField(
    WidgetTester tester,
    String key,
    String value,
  ) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.enterText(finder, value);
    await tester.pump();
  }

  Future<void> fillValidForm(WidgetTester tester) async {
    await enterField(tester, 'field-nama', '  Budi Santoso  ');
    await enterField(tester, 'field-phone', '081234567890');
    await enterField(tester, 'field-brand', '  Samsung  ');
    await enterField(tester, 'field-complaint', '  Layar retak  ');
    await enterField(tester, 'field-cost', '350000');
  }

  testWidgets('form kosong menampilkan semua pesan validasi', (tester) async {
    final repository = _CountingRepository();
    await pumpForm(tester, repository: repository);

    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();

    expect(repository.insertCalls, 0);
    expect(find.text('Nama pelanggan wajib diisi.'), findsOneWidget);
    expect(find.text('Nomor HP wajib diisi.'), findsOneWidget);
    expect(find.text('Merek perangkat wajib diisi.'), findsOneWidget);
    expect(find.text('Keluhan wajib diisi.'), findsOneWidget);
  });

  testWidgets('date picker memakai locale Indonesia', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byKey(const ValueKey('field-date')));
    await tester.pumpAndSettle();

    final dialog = find.byType(DatePickerDialog);
    expect(dialog, findsOneWidget);
    expect(
      Localizations.localeOf(tester.element(dialog)),
      const Locale('id', 'ID'),
    );

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('simpan valid mengirim draft dan membuka detail', (tester) async {
    final repository = _CountingRepository();
    await pumpForm(tester, repository: repository);

    await tester.tap(find.byKey(const ValueKey('device-hp')));
    await tester.pump();
    await fillValidForm(tester);

    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();

    expect(repository.insertCalls, 1);
    final draft = repository.lastDraft!;
    expect(draft.customerName, 'Budi Santoso');
    expect(draft.phone, '081234567890');
    expect(draft.deviceType, DeviceType.hp);
    expect(draft.brand, 'Samsung');
    expect(draft.complaint, 'Layar retak');
    expect(draft.estimatedCost, 350000);
    expect(DateUtils.isSameDay(draft.dateIn, DateTime.now()), isTrue);

    expect(find.byType(ServiceDetailScreen), findsOneWidget);
    expect(find.text('Servis SRV-001 tersimpan.'), findsOneWidget);
  });

  testWidgets('tombol simpan tidak bisa ditekan dua kali', (tester) async {
    final repository = _CountingRepository()..gate = Completer<void>();
    await pumpForm(tester, repository: repository);
    await fillValidForm(tester);

    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pump();
    expect(repository.insertCalls, 1);

    await tester.tap(
      find.byKey(const ValueKey('button-save')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(repository.insertCalls, 1);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(repository.insertCalls, 1);
  });

  testWidgets('gagal simpan menampilkan SnackBar dan isian tetap',
      (tester) async {
    final repository = _CountingRepository()..failNextInsert = true;
    await pumpForm(tester, repository: repository);
    await fillValidForm(tester);

    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();

    expect(find.text('Servis gagal disimpan. Coba lagi.'), findsOneWidget);
    expect(find.byType(ServiceDetailScreen), findsNothing);
    expect(find.text('  Budi Santoso  '), findsOneWidget);
    expect(find.text('  Samsung  '), findsOneWidget);
    expect(find.text('  Layar retak  '), findsOneWidget);
    expect(find.text('350000'), findsWidgets);

    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('button-save')),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('kembali saat form terisi meminta konfirmasi', (tester) async {
    await pumpForm(tester, push: true);
    await enterField(tester, 'field-nama', 'Budi');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Buang perubahan?'), findsOneWidget);

    await tester.tap(find.text('Lanjut mengisi'));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceFormScreen), findsOneWidget);
    expect(find.text('Budi'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buang'));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceFormScreen), findsNothing);
  });

  testWidgets('dua penyimpanan berurutan mendapat nomor berbeda',
      (tester) async {
    final repository = _CountingRepository();
    await pumpForm(tester, repository: repository, push: true);

    await fillValidForm(tester);
    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();
    expect(find.text('Servis SRV-001 tersimpan.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka form'));
    await tester.pumpAndSettle();

    await fillValidForm(tester);
    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();
    expect(find.text('Servis SRV-002 tersimpan.'), findsOneWidget);
  });

  testWidgets('tidak overflow di lebar 360 dan skala font 1,3', (tester) async {
    await pumpForm(
      tester,
      size: const Size(360, 800),
      textScale: 1.3,
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('foto galeri tampil dan path ikut tersimpan', (tester) async {
    final repository = _CountingRepository();
    final storage = _FakePhotoStorage();
    final photo = createPhotoFixture();
    storage.result = PhotoPickResult.picked(photo.path);
    await pumpForm(
      tester,
      repository: repository,
      photoStorage: storage,
    );

    await tester.tap(find.byKey(const ValueKey('photo-gallery')));
    await tester.pumpAndSettle();

    expect(storage.lastSource, ImageSource.gallery);
    expect(find.byKey(const ValueKey('photo-preview')), findsOneWidget);

    await fillValidForm(tester);
    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();

    expect(repository.lastDraft!.photoPath, photo.path);
    expect(find.byType(ServiceDetailScreen), findsOneWidget);
  });

  testWidgets('batal pilih foto tidak menandai form berubah', (tester) async {
    final storage = _FakePhotoStorage();
    await pumpForm(tester, photoStorage: storage, push: true);

    await tester.tap(find.byKey(const ValueKey('photo-camera')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('photo-preview')), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceFormScreen), findsNothing);
  });

  testWidgets('izin kamera ditolak menampilkan pesan tanpa merusak form',
      (tester) async {
    final storage = _FakePhotoStorage()
      ..result = const PhotoPickResult.denied();
    await pumpForm(tester, photoStorage: storage);

    await tester.tap(find.byKey(const ValueKey('photo-camera')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Izin kamera ditolak'), findsOneWidget);
    expect(find.byKey(const ValueKey('photo-preview')), findsNothing);
    expect(find.byKey(const ValueKey('button-save')), findsOneWidget);
  });

  testWidgets('hapus foto mengosongkan path dan menghapus file draft',
      (tester) async {
    final repository = _CountingRepository();
    final storage = _FakePhotoStorage();
    final photo = createPhotoFixture();
    storage.result = PhotoPickResult.picked(photo.path);
    await pumpForm(
      tester,
      repository: repository,
      photoStorage: storage,
    );

    await tester.tap(find.byKey(const ValueKey('photo-gallery')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('photo-remove')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('photo-preview')), findsNothing);
    expect(storage.deleted, contains(photo.path));

    await fillValidForm(tester);
    await tester.tap(find.byKey(const ValueKey('button-save')));
    await tester.pumpAndSettle();

    expect(repository.lastDraft!.photoPath, isNull);
  });
}
