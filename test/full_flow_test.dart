import 'dart:io';

import 'package:antrean_servis/data/app_database.dart';
import 'package:antrean_servis/data/sqflite_service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final DateTime _now = DateTime(2026, 11, 28, 10);

ServiceDraft draft(String name, {DateTime? dateIn, int? estimatedCost}) {
  return ServiceDraft(
    customerName: name,
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Mati total',
    estimatedCost: estimatedCost,
    dateIn: dateIn,
  );
}

void main() {
  late AppDatabase database;
  late ServiceProvider provider;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = AppDatabase(path: inMemoryDatabasePath);
    provider = ServiceProvider(
      SqfliteServiceRepository(database, clock: () => _now),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('database baru kosong, tidak ada data contoh', () async {
    await provider.load();

    expect(provider.state, LoadState.ready);
    expect(provider.items, isEmpty);
    expect(provider.recent, isEmpty);
    expect(provider.summaryFor(_now).inCount, 0);
    expect(provider.nextQueueCode, 'SRV-001');
  });

  test('simpan tiga kali menghasilkan SRV-001 sampai SRV-003', () async {
    await provider.load();
    await provider.create(draft('Budi Santoso'));
    await provider.create(draft('Siti Aminah'));
    await provider.create(draft('Andi Pratama'));

    // Tanggal masuk sama, jadi id terbesar tampil lebih dulu sesuai kontrak.
    expect(
      provider.items.map((s) => s.queueCode),
      ['SRV-003', 'SRV-002', 'SRV-001'],
    );
    expect(provider.countFor(null), 3);
    expect(provider.countFor(ServiceStatus.diterima), 3);
  });

  test('entri dengan tanggal mundur masuk ke posisi yang benar', () async {
    await provider.load();
    final newest = await provider.create(draft('Baru', dateIn: _now));
    final oldest = await provider.create(
      draft('Lama', dateIn: _now.subtract(const Duration(days: 10))),
    );
    final middle = await provider.create(
      draft('Tengah', dateIn: _now.subtract(const Duration(days: 2))),
    );

    expect(
      provider.items.map((s) => s.id),
      [newest.id, middle.id, oldest.id],
    );
    expect(provider.recent.first.id, newest.id);
  });

  test('pencarian kode antrean dan BUDI menemukan data yang tepat', () async {
    await provider.load();
    await provider.create(draft('Budi Santoso'));
    await provider.create(draft('Siti Aminah'));

    provider.setQuery('srv-00');
    expect(provider.items, hasLength(2));

    provider.setQuery('srv-002');
    expect(provider.items.single.customerName, 'Siti Aminah');

    provider.setQuery('BUDI');
    expect(provider.items.single.queueCode, 'SRV-001');

    provider.setQuery('tidak-ada');
    expect(provider.items, isEmpty);

    provider.setQuery('');
    expect(provider.items, hasLength(2));
  });

  test('filter status dan jumlah mengikuti perubahan status', () async {
    await provider.load();
    final first = await provider.create(draft('Budi Santoso'));
    await provider.create(draft('Siti Aminah'));
    await provider.advanceStatus(first.id);

    provider.setFilter(ServiceStatus.dicek);
    expect(provider.items.single.id, first.id);
    expect(provider.countFor(ServiceStatus.dicek), 1);
    expect(provider.countFor(ServiceStatus.diterima), 1);

    provider.setFilter(null);
    expect(provider.items, hasLength(2));
  });

  test('semua status bisa dilewati dan riwayat berisi lima baris', () async {
    await provider.load();
    final service = await provider.create(draft('Budi Santoso'));

    await provider.advanceStatus(service.id);
    await provider.advanceStatus(service.id);
    await provider.advanceStatus(service.id, finalCost: 250000);
    await provider.advanceStatus(service.id);

    final detail = provider.findById(service.id)!;
    expect(detail.status, ServiceStatus.diambil);
    expect(detail.dateDone, _now);
    expect(detail.dateTaken, _now);
    expect(detail.finalCost, 250000);
    expect(await provider.historyFor(service.id), hasLength(5));

    await expectLater(
      provider.advanceStatus(service.id),
      throwsA(isA<StateError>()),
    );
  });

  test('ringkasan hari ini cocok dengan perhitungan manual', () async {
    await provider.load();
    await provider.create(draft('Masuk Hari Ini'));
    await provider.create(draft('Masih Antre'));

    final taken = await provider.create(
      draft('Diambil Hari Ini', dateIn: _now.subtract(const Duration(days: 3))),
    );
    await provider.advanceStatus(taken.id);
    await provider.advanceStatus(taken.id);
    await provider.advanceStatus(taken.id, finalCost: 350000);
    await provider.advanceStatus(taken.id);

    final doneNotTaken = await provider.create(draft('Selesai Belum Diambil'));
    await provider.advanceStatus(doneNotTaken.id);
    await provider.advanceStatus(doneNotTaken.id);
    await provider.advanceStatus(doneNotTaken.id, finalCost: 90000);

    final summary = provider.summaryFor(_now);
    // Tiga servis masuk hari ini. 'Diambil Hari Ini' masuk tiga hari lalu,
    // jadi tidak dihitung meski selesai dan diambil hari ini.
    expect(summary.inCount, 3);
    expect(summary.doneCount, 2);
    expect(summary.revenue, 350000);
  });

  test('data bertahan setelah database ditutup dan dibuka lagi', () async {
    final dir = await Directory.systemTemp.createTemp('antrean_flow_');
    final path = join(dir.path, 'flow.db');
    try {
      final first = AppDatabase(path: path);
      final firstProvider = ServiceProvider(
        SqfliteServiceRepository(first, clock: () => _now),
      );
      await firstProvider.load();
      final service = await firstProvider.create(draft('Budi Santoso'));
      await firstProvider.advanceStatus(service.id);
      await first.close();

      final second = AppDatabase(path: path);
      final secondProvider = ServiceProvider(
        SqfliteServiceRepository(second, clock: () => _now),
      );
      await secondProvider.load();

      expect(secondProvider.items.single.queueCode, 'SRV-001');
      expect(secondProvider.items.single.status, ServiceStatus.dicek);
      expect(secondProvider.nextQueueCode, 'SRV-002');
      expect(await secondProvider.historyFor(service.id), hasLength(2));
      await second.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
