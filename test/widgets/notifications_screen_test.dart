import 'package:antrean_servis/core/formatters.dart';
import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:antrean_servis/screens/notifications_screen.dart';
import 'package:antrean_servis/screens/service_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  Future<ServiceProvider> pumpNotifications(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ServiceProvider(InMemoryServiceRepository.seeded());
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: NotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return provider;
  }

  testWidgets('menampilkan grup dan aktivitas servis', (tester) async {
    final provider = await pumpNotifications(tester);
    final budi = provider.allServices.firstWhere(
      (service) => service.queueCode == 'SRV-001',
    );

    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text(formatTanggalBulan(budi.dateIn)), findsOneWidget);
    expect(find.text('Servis SRV-006 diterima'), findsOneWidget);
    expect(find.text('Servis SRV-004 selesai'), findsOneWidget);
    expect(find.text('Servis SRV-003 lewat 4 hari'), findsOneWidget);
  });

  testWidgets('ketuk notifikasi membuka detail servis', (tester) async {
    await pumpNotifications(tester);

    await tester.tap(find.byKey(const ValueKey('received-6')));
    await tester.pumpAndSettle();

    expect(find.byType(ServiceDetailScreen), findsOneWidget);
    expect(find.text('SRV-006'), findsOneWidget);
  });
}
