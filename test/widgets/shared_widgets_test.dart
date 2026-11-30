import 'package:antrean_servis/app.dart';
import 'package:antrean_servis/core/status_meta.dart';
import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:antrean_servis/screens/home_screen.dart';
import 'package:antrean_servis/widgets/overdue_badge.dart';
import 'package:antrean_servis/widgets/service_card.dart';
import 'package:antrean_servis/widgets/state_views.dart';
import 'package:antrean_servis/widgets/status_badge.dart';
import 'package:antrean_servis/widgets/summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

Service _sampleService({
  ServiceStatus status = ServiceStatus.dikerjakan,
  DateTime? dateIn,
}) {
  final start = dateIn ?? DateTime(2026, 11, 20);
  return Service(
    id: 1,
    queueSeq: 12,
    queueCode: 'SRV-012',
    customerName: 'Budi Santoso',
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Tidak bisa nyala',
    status: status,
    dateIn: start,
    createdAt: start,
    updatedAt: start,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('StatusBadge', () {
    testWidgets('menampilkan teks dan warna sesuai styleForStatus',
        (tester) async {
      for (final status in ServiceStatus.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: StatusBadge(status: status)),
          ),
        );

        final textWidget = tester.widget<Text>(find.text(status.label));
        final expected = styleForStatus(status);
        expect(textWidget.style?.color, expected.foreground);

        final container = tester.widget<Container>(find.byType(Container));
        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, expected.background);
      }
    });
  });

  group('OverdueBadge', () {
    testWidgets('tampil saat lewat lebih dari 3 hari dan belum selesai',
        (tester) async {
      final service = _sampleService(dateIn: DateTime(2026, 11, 20));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OverdueBadge(
              service: service,
              now: DateTime(2026, 11, 24),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.schedule), findsOneWidget);
      expect(find.text('Lewat 4 hari'), findsOneWidget);
    });

    testWidgets('sembunyi bila belum lewat waktu atau sudah selesai',
        (tester) async {
      final notOverdue = _sampleService(dateIn: DateTime(2026, 11, 22));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OverdueBadge(
              service: notOverdue,
              now: DateTime(2026, 11, 24),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.schedule), findsNothing);

      final done = _sampleService(
        status: ServiceStatus.selesai,
        dateIn: DateTime(2026, 11, 10),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OverdueBadge(
              service: done,
              now: DateTime(2026, 11, 24),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.schedule), findsNothing);
    });
  });

  group('ServiceCard', () {
    testWidgets('menampilkan data lengkap, tanggal formatTanggal, dan onTap',
        (tester) async {
      var tapped = false;
      final service = _sampleService(dateIn: DateTime(2026, 11, 20));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceCard(
              service: service,
              now: DateTime(2026, 11, 24),
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('SRV-012'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('Lenovo · Laptop'), findsOneWidget);
      expect(find.text('Dikerjakan'), findsOneWidget);
      expect(find.text('Masuk 20 Nov 2026'), findsOneWidget);
      expect(find.text('Lewat 4 hari'), findsOneWidget);

      await tester.tap(find.byType(ServiceCard));
      expect(tapped, isTrue);
    });

    testWidgets('tidak overflow pada skala font 1,3 dan lebar sempit',
        (tester) async {
      final service = Service(
        id: 2,
        queueSeq: 105,
        queueCode: 'SRV-105',
        customerName: 'Pelanggan Dengan Nama Sangat Panjang Sekali Di Konter',
        phone: '081234567890',
        deviceType: DeviceType.hp,
        brand: 'Samsung Galaxy Ultra',
        complaint: 'Layar retak',
        status: ServiceStatus.dicek,
        dateIn: DateTime(2026, 11, 20),
        createdAt: DateTime(2026, 11, 20),
        updatedAt: DateTime(2026, 11, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: SizedBox(
                width: 320,
                child: ServiceCard(
                  service: service,
                  now: DateTime(2026, 11, 26),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('SummaryCard dan state views', () {
    testWidgets('SummaryCard menampilkan angka dan label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SummaryCard(
              label: 'Masuk hari ini',
              value: '12',
              icon: Icons.build_outlined,
            ),
          ),
        ),
      );

      expect(find.text('12'), findsOneWidget);
      expect(find.text('Masuk hari ini'), findsOneWidget);
    });

    testWidgets('EmptyState, ErrorState, dan LoadingState berfungsi',
        (tester) async {
      var acted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyState(
              message: 'Belum ada servis masuk.',
              actionLabel: 'Servis baru',
              onAction: () => acted = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Servis baru'));
      expect(acted, isTrue);

      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorState(
              message: 'Data gagal dimuat.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Coba lagi'));
      expect(retried, isTrue);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: LoadingState()),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('RootShell floating glass dock berpindah tab tanpa overflow',
        (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 780),
            textScaler: TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: ChangeNotifierProvider(
            create: (_) =>
                ServiceProvider(InMemoryServiceRepository.seeded())..load(),
            child: const AntreanServisApp(),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Beranda'), findsOneWidget);
      expect(find.byTooltip('Servis baru'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Antrean'));
      await tester.pumpAndSettle();

      expect(find.text('Antrean'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Beranda menampilkan ringkasan dan servis terbaru',
        (tester) async {
      tester.view.physicalSize = const Size(420, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) =>
              ServiceProvider(InMemoryServiceRepository.seeded())..load(),
          child: MaterialApp(
            home: HomeScreen(
              onSeeAll: () {},
              onNewService: () {},
              onOpenNotifications: () {},
              onOpenSettings: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Brave Service'), findsOneWidget);
      expect(find.text('Ringkasan hari ini'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Pendapatan'), findsOneWidget);
      expect(find.text('SRV-007'), findsOneWidget);
      expect(find.text('Servis terbaru'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
