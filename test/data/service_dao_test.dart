import 'dart:io';

import 'package:antrean_servis/data/app_database.dart';
import 'package:antrean_servis/data/service_dao.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final DateTime _now = DateTime(2026, 11, 28, 10);

ServiceDraft draft({DateTime? dateIn, int? estimatedCost, String? photoPath}) {
  return ServiceDraft(
    customerName: 'Budi Santoso',
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Mati total',
    estimatedCost: estimatedCost,
    photoPath: photoPath,
    dateIn: dateIn,
  );
}

void main() {
  late AppDatabase database;
  late ServiceDao dao;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = AppDatabase(path: inMemoryDatabasePath);
    dao = ServiceDao(database, clock: () => _now);
  });

  tearDown(() async {
    await database.close();
  });

  test('T-09 tiga insert menghasilkan SRV-001 sampai SRV-003', () async {
    final codes = <String>[];
    for (var i = 0; i < 3; i++) {
      codes.add((await dao.insert(draft())).queueCode);
    }
    expect(codes, ['SRV-001', 'SRV-002', 'SRV-003']);
  });

  test('T-10 nomor tidak dipakai ulang setelah baris terakhir dihapus',
      () async {
    await dao.insert(draft());
    await dao.insert(draft());
    final third = await dao.insert(draft());
    final db = await database.database;
    await db.delete('services', where: 'id = ?', whereArgs: [third.id]);

    final next = await dao.insert(draft());
    expect(next.queueCode, 'SRV-004');
  });

  test('insert menulis riwayat pertama dengan fromStatus null', () async {
    final service = await dao.insert(draft());
    final history = await dao.findHistory(service.id);

    expect(history, hasLength(1));
    expect(history.single.fromStatus, isNull);
    expect(history.single.toStatus, ServiceStatus.diterima);
    expect(history.single.changedAt, _now);
  });

  test('data bertahan setelah database ditutup dan dibuka kembali', () async {
    final dir = await Directory.systemTemp.createTemp('antrean_test_');
    final path = join(dir.path, 'test.db');
    final first = AppDatabase(path: path);
    try {
      await ServiceDao(first, clock: () => _now).insert(draft());
      await first.close();

      final second = AppDatabase(path: path);
      final rows = await ServiceDao(second).findAll();
      expect(rows.single.queueCode, 'SRV-001');
      expect(rows.single.status, ServiceStatus.diterima);
      expect(
          (await ServiceDao(second).findHistory(rows.single.id)), hasLength(1));
      await second.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('insert menyimpan photoPath dan findAll mengembalikannya', () async {
    const path = '/data/user/0/id.app/files/foto/srv-001.jpg';
    final service = await dao.insert(draft(photoPath: path));

    expect(service.photoPath, path);
    final rows = await dao.findAll();
    expect(rows.single.photoPath, path);
  });

  test('insert tanpa foto menghasilkan photoPath null', () async {
    final service = await dao.insert(draft());

    expect(service.photoPath, isNull);
    expect((await dao.findById(service.id)).photoPath, isNull);
  });

  test('photoPath bertahan setelah database ditutup dan dibuka kembali',
      () async {
    final dir = await Directory.systemTemp.createTemp('antrean_foto_');
    final path = join(dir.path, 'test.db');
    const photoPath = '/storage/emulated/0/Android/data/foto/srv-001.jpg';
    final first = AppDatabase(path: path);
    try {
      await ServiceDao(first, clock: () => _now)
          .insert(draft(photoPath: photoPath));
      await first.close();

      final second = AppDatabase(path: path);
      final rows = await ServiceDao(second).findAll();
      expect(rows.single.photoPath, photoPath);
      await second.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('insert memberi remoteId unik dan menandai baris dirty', () async {
    final first = await dao.insert(draft());
    final second = await dao.insert(draft());

    expect(first.remoteId, isNotNull);
    expect(second.remoteId, isNotNull);
    expect(first.remoteId, isNot(second.remoteId));
    expect(first.syncedAt, isNull);
    expect(first.isDirty, isTrue);
  });

  test('updateStatus menandai baris dirty lagi tanpa menghapus syncedAt',
      () async {
    final service = await dao.insert(draft());
    final db = await database.database;
    await db.update(
      'services',
      {
        'is_dirty': 0,
        'synced_at': _now.millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [service.id],
    );

    final updated = await dao.updateStatus(service.id, ServiceStatus.dicek);

    expect(updated.isDirty, isTrue);
    expect(updated.syncedAt, _now);
  });

  test('findAll mengurutkan dateIn terbaru lalu id terbesar', () async {
    final oldest = await dao.insert(draft(dateIn: DateTime(2026, 11, 20)));
    final sameDay1 = await dao.insert(draft(dateIn: DateTime(2026, 11, 25)));
    final sameDay2 = await dao.insert(draft(dateIn: DateTime(2026, 11, 25)));
    final newest = await dao.insert(draft(dateIn: DateTime(2026, 11, 27)));

    expect(
      (await dao.findAll()).map((s) => s.id).toList(),
      [newest.id, sameDay2.id, sameDay1.id, oldest.id],
    );
  });

  test('insert gagal membatalkan transaksi dan tidak menghabiskan nomor',
      () async {
    await expectLater(
      dao.insert(draft(estimatedCost: -1)),
      throwsA(isA<DatabaseException>()),
    );
    expect(await dao.findAll(), isEmpty);

    final db = await database.database;
    expect(await db.query('status_history'), isEmpty);
    expect((await dao.insert(draft())).queueCode, 'SRV-001');
  });

  test('foreign key aktif: riwayat tanpa servis ditolak', () async {
    final db = await database.database;
    await expectLater(
      db.insert('status_history', {
        'service_id': 999,
        'to_status': 'diterima',
        'changed_at': _now.millisecondsSinceEpoch,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('updateStatus mengubah status dan menambah riwayat berurutan', () async {
    final service = await dao.insert(draft());
    final updated = await dao.updateStatus(service.id, ServiceStatus.dicek);

    expect(updated.status, ServiceStatus.dicek);
    final history = await dao.findHistory(service.id);
    expect(history.map((h) => h.toStatus), [
      ServiceStatus.diterima,
      ServiceStatus.dicek,
    ]);
    expect(history.last.fromStatus, ServiceStatus.diterima);
  });

  test('updateStatus pada id yang tidak ada melempar StateError', () async {
    await expectLater(
      dao.updateStatus(999, ServiceStatus.dicek),
      throwsA(isA<StateError>()),
    );
  });

  test('updateStatus menolak lompatan status', () async {
    final service = await dao.insert(draft());

    await expectLater(
      dao.updateStatus(service.id, ServiceStatus.dikerjakan),
      throwsA(isA<StateError>()),
    );
    expect((await dao.findById(service.id)).status, ServiceStatus.diterima);
    expect(await dao.findHistory(service.id), hasLength(1));
  });

  test('updateStatus menolak status mundur', () async {
    final service = await dao.insert(draft());
    await dao.updateStatus(service.id, ServiceStatus.dicek);

    await expectLater(
      dao.updateStatus(service.id, ServiceStatus.diterima),
      throwsA(isA<StateError>()),
    );
    expect((await dao.findById(service.id)).status, ServiceStatus.dicek);
    expect(await dao.findHistory(service.id), hasLength(2));
  });

  test('updateStatus menolak pengulangan status yang sama', () async {
    final service = await dao.insert(draft());
    await dao.updateStatus(service.id, ServiceStatus.dicek);

    // Dua aksi yang membaca status lama sama-sama membidik dicek. Yang kedua
    // harus gagal, bukan menulis riwayat ganda.
    await expectLater(
      dao.updateStatus(service.id, ServiceStatus.dicek),
      throwsA(isA<StateError>()),
    );
    expect(await dao.findHistory(service.id), hasLength(2));
  });
}
