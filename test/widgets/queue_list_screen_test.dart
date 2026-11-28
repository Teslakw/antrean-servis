import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:antrean_servis/screens/queue_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  Future<void> pumpQueue(
    WidgetTester tester, {
    ServiceProvider? provider,
  }) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final serviceProvider =
        provider ?? ServiceProvider(InMemoryServiceRepository.seeded());
    if (serviceProvider.state == LoadState.idle) {
      await serviceProvider.load();
    }

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: serviceProvider,
        child: const MaterialApp(home: QueueListScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan pencarian, filter, dan kartu servis',
      (tester) async {
    await pumpQueue(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Diterima'), findsWidgets);
    expect(find.text('Selesai'), findsWidgets);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Dewi Lestari'), findsOneWidget);
  });

  testWidgets('pencarian memakai jeda 300 ms dan menyaring nama',
      (tester) async {
    await pumpQueue(tester);

    await tester.enterText(find.byType(TextField), 'Budi');
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Siti Aminah'), findsNothing);
  });

  testWidgets('filter status menyaring kartu', (tester) async {
    await pumpQueue(tester);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-420, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-selesai')));
    await tester.pumpAndSettle();

    expect(find.text('Rina Wulandari'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsNothing);
  });

  testWidgets('hasil kosong punya tombol hapus filter', (tester) async {
    await pumpQueue(tester);

    await tester.enterText(find.byType(TextField), 'tidak-ada');
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada hasil'), findsOneWidget);
    expect(find.text('Hapus filter'), findsOneWidget);

    await tester.tap(find.text('Hapus filter'));
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Tidak ada hasil'), findsNothing);
  });

  testWidgets('keadaan belum ada data dibedakan dari hasil kosong',
      (tester) async {
    final provider = ServiceProvider(InMemoryServiceRepository());
    await pumpQueue(tester, provider: provider);

    expect(find.text('Belum ada servis'), findsOneWidget);
    expect(find.text('Tidak ada hasil'), findsNothing);
  });
}
