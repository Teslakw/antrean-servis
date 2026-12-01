import 'dart:io';

import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:antrean_servis/screens/service_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _PhotoRepository extends InMemoryServiceRepository {
  _PhotoRepository(this.photoPath);

  final String photoPath;

  @override
  Future<List<Service>> findAll() async {
    final services = await InMemoryServiceRepository.seeded().findAll();
    return [
      for (final service in services)
        service.id == 1 ? service.copyWith(photoPath: photoPath) : service,
    ];
  }
}

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    tempDirectory = Directory.systemTemp.createTempSync('service_detail_photo');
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

  Future<ServiceProvider> pumpDetail(
    WidgetTester tester, {
    required int serviceId,
    ServiceRepository? repository,
    Size size = const Size(420, 1000),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ServiceProvider(
      repository ?? InMemoryServiceRepository.seeded(),
    );
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: ServiceDetailScreen(serviceId: serviceId),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return provider;
  }

  testWidgets('menampilkan info servis, biaya, dan riwayat', (tester) async {
    await pumpDetail(tester, serviceId: 6);

    expect(find.text('SRV-006'), findsOneWidget);
    expect(find.text('Dewi Lestari'), findsOneWidget);
    expect(find.text('Acer'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('Keyboard tidak berfungsi'), findsOneWidget);
    expect(find.text('Belum diestimasi'), findsOneWidget);
    expect(find.text('Ubah ke Dicek'), findsOneWidget);
    expect(find.text('Diterima'), findsWidgets);
  });

  testWidgets('tombol ubah status memajukan satu langkah', (tester) async {
    final provider = await pumpDetail(tester, serviceId: 6);

    await tester.tap(find.text('Ubah ke Dicek'));
    await tester.pumpAndSettle();

    expect(provider.findById(6)!.status, ServiceStatus.dicek);
    expect(find.text('Ubah ke Dikerjakan'), findsOneWidget);
    expect(await provider.historyFor(6), hasLength(2));
  });

  testWidgets('dialog Selesai memakai estimasi dan bisa dibatalkan',
      (tester) async {
    final provider = await pumpDetail(tester, serviceId: 3);

    await tester.tap(find.text('Ubah ke Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Biaya final'), findsWidgets);
    expect(find.text('200000'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(provider.findById(3)!.status, ServiceStatus.dikerjakan);
  });

  testWidgets('menyimpan biaya final mengubah status menjadi Selesai',
      (tester) async {
    final provider = await pumpDetail(tester, serviceId: 3);

    await tester.tap(find.text('Ubah ke Selesai'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '300000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    final service = provider.findById(3)!;
    expect(service.status, ServiceStatus.selesai);
    expect(service.finalCost, 300000);
    expect(find.text('Ubah ke Diambil'), findsOneWidget);
  });

  testWidgets('ringkasan biaya tampil di detail', (tester) async {
    await pumpDetail(tester, serviceId: 4);

    expect(find.text('BIAYA FINAL'), findsOneWidget);
    expect(find.text('Rp 200.000'), findsOneWidget);
    expect(find.text('Rp 200.000'), findsOneWidget);
    expect(find.text('Rp 180.000'), findsOneWidget);
  });

  testWidgets('tombol nota hanya tampil saat servis selesai atau diambil',
      (tester) async {
    await pumpDetail(tester, serviceId: 3);
    expect(find.text('Bagikan nota'), findsNothing);

    await pumpDetail(tester, serviceId: 4);
    expect(find.text('Bagikan nota'), findsOneWidget);
    expect(find.text('Ubah ke Diambil'), findsOneWidget);

    await pumpDetail(tester, serviceId: 5);
    expect(find.text('Bagikan nota'), findsOneWidget);
    expect(find.textContaining('Ubah ke'), findsNothing);
  });

  testWidgets('detail tidak overflow di lebar 360 dan skala font 1,3',
      (tester) async {
    await pumpDetail(
      tester,
      serviceId: 4,
      size: const Size(360, 800),
      textScale: 1.3,
    );

    expect(find.text('Bagikan nota'), findsOneWidget);
    expect(find.text('Ubah ke Diambil'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('tombol kabari pelanggan hanya tampil saat selesai atau diambil',
      (tester) async {
    await pumpDetail(tester, serviceId: 3);
    expect(find.text('Kabari pelanggan'), findsNothing);

    await pumpDetail(tester, serviceId: 4);
    expect(find.text('Kabari pelanggan'), findsOneWidget);
    expect(find.text('Bagikan nota'), findsOneWidget);

    await pumpDetail(tester, serviceId: 5);
    expect(find.text('Kabari pelanggan'), findsOneWidget);
  });

  testWidgets('WhatsApp tidak tersedia menampilkan pesan dan tombol salin',
      (tester) async {
    String? copied;
    const urlLauncherChannel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      urlLauncherChannel,
      (call) async => false,
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        urlLauncherChannel,
        null,
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await pumpDetail(tester, serviceId: 4);
    await tester.tap(find.text('Kabari pelanggan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Halo Rina Wulandari'), findsOneWidget);
    expect(find.text('Salin'), findsOneWidget);

    await tester.tap(find.text('Salin'));
    await tester.pump();

    expect(copied, contains('SRV-004'));
    expect(copied, contains('Rp 180.000'));
  });

  testWidgets('Diambil memakai konfirmasi dan tidak menyisakan tombol',
      (tester) async {
    final provider = await pumpDetail(tester, serviceId: 4);

    await tester.tap(find.text('Ubah ke Diambil'));
    await tester.pumpAndSettle();
    expect(find.text('Tandai diambil?'), findsOneWidget);
    expect(find.text('Rp 180.000'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(provider.findById(4)!.status, ServiceStatus.selesai);

    await tester.tap(find.text('Ubah ke Diambil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, ambil'));
    await tester.pumpAndSettle();

    expect(provider.findById(4)!.status, ServiceStatus.diambil);
    expect(find.textContaining('Ubah ke'), findsNothing);
    expect(find.text('Bagikan nota'), findsOneWidget);
  });

  testWidgets('menampilkan file foto kondisi asli bila masih ada',
      (tester) async {
    final photo = createPhotoFixture();
    await pumpDetail(
      tester,
      serviceId: 1,
      repository: _PhotoRepository(photo.path),
    );

    expect(find.byKey(const ValueKey('detail-photo-file')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-photo-asset')), findsNothing);
  });

  testWidgets('memakai aset perangkat bila file foto sudah hilang',
      (tester) async {
    await pumpDetail(
      tester,
      serviceId: 1,
      repository: _PhotoRepository('${tempDirectory.path}/hilang.jpg'),
    );

    expect(find.byKey(const ValueKey('detail-photo-file')), findsNothing);
    expect(find.byKey(const ValueKey('detail-photo-asset')), findsOneWidget);
  });
}
