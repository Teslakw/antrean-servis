import 'dart:io';

import 'package:antrean_servis/data/app_database.dart';
import 'package:antrean_servis/data/service_dao.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final DateTime _now = DateTime(2026, 11, 28, 10);
const String _legacyPhotoPath = '/data/user/0/id.app/files/foto/srv-001.jpg';

/// Skema versi 1 apa adanya, sebelum kolom `photo_path` dan kolom sinkron.
const List<String> _schemaV1 = [
  '''
  CREATE TABLE services (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    queue_seq       INTEGER NOT NULL UNIQUE,
    queue_code      TEXT    NOT NULL UNIQUE,
    customer_name   TEXT    NOT NULL,
    phone           TEXT    NOT NULL,
    device_type     TEXT    NOT NULL CHECK (device_type IN ('laptop','hp')),
    brand           TEXT    NOT NULL,
    complaint       TEXT    NOT NULL,
    note            TEXT,
    estimated_cost  INTEGER CHECK (estimated_cost IS NULL OR estimated_cost >= 0),
    final_cost      INTEGER CHECK (final_cost IS NULL OR final_cost >= 0),
    status          TEXT    NOT NULL CHECK (status IN ('diterima','dicek','dikerjakan','selesai','diambil')),
    date_in         INTEGER NOT NULL,
    date_done       INTEGER,
    date_taken      INTEGER,
    created_at      INTEGER NOT NULL,
    updated_at      INTEGER NOT NULL
  )
  ''',
  'CREATE INDEX idx_services_status ON services(status)',
  'CREATE INDEX idx_services_date_in ON services(date_in)',
  '''
  CREATE TABLE status_history (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    service_id  INTEGER NOT NULL REFERENCES services(id) ON DELETE CASCADE,
    from_status TEXT,
    to_status   TEXT NOT NULL,
    changed_at  INTEGER NOT NULL,
    note        TEXT
  )
  ''',
  'CREATE INDEX idx_history_service ON status_history(service_id, changed_at)',
  '''
  CREATE TABLE app_meta (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
  )
  ''',
];

/// Membuat file database seperti yang ditulis aplikasi versi [version],
/// lengkap dengan satu servis dan penghitung antreannya.
Future<void> createLegacyDatabase(
  String path, {
  required int version,
}) async {
  final db = await databaseFactory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        for (final sql in _schemaV1) {
          await db.execute(sql);
        }
        if (version >= 2) {
          await db.execute('ALTER TABLE services ADD COLUMN photo_path TEXT');
        }
        await db.insert('app_meta', {
          'key': 'last_queue_seq',
          'value': '1',
        });
        final id = await db.insert('services', {
          'queue_seq': 1,
          'queue_code': 'SRV-001',
          'customer_name': 'Siti Aminah',
          'phone': '081298765432',
          'device_type': 'hp',
          'brand': 'Samsung',
          'complaint': 'Layar retak',
          if (version >= 2) 'photo_path': _legacyPhotoPath,
          'status': 'diterima',
          'date_in': _now.millisecondsSinceEpoch,
          'created_at': _now.millisecondsSinceEpoch,
          'updated_at': _now.millisecondsSinceEpoch,
        });
        await db.insert('status_history', {
          'service_id': id,
          'to_status': 'diterima',
          'changed_at': _now.millisecondsSinceEpoch,
        });
      },
    ),
  );
  await db.close();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('database baru langsung versi 3 dengan kolom foto dan sinkron',
      () async {
    final database = AppDatabase(path: inMemoryDatabasePath);
    try {
      final db = await database.database;
      expect(await db.getVersion(), 3);
      final columns = (await db.rawQuery('PRAGMA table_info(services)'))
          .map((column) => column['name']);
      expect(
        columns,
        containsAll(['photo_path', 'remote_id', 'synced_at', 'is_dirty']),
      );
    } finally {
      await database.close();
    }
  });

  test('database versi 1 naik ke versi 3 tanpa kehilangan data', () async {
    final dir = await Directory.systemTemp.createTemp('antrean_migrasi_');
    final path = join(dir.path, 'v1.db');
    try {
      await createLegacyDatabase(path, version: 1);

      final database = AppDatabase(path: path);
      try {
        final db = await database.database;
        expect(await db.getVersion(), 3);

        final columns = (await db.rawQuery('PRAGMA table_info(services)'))
            .map((column) => column['name']);
        expect(
          columns,
          containsAll(['photo_path', 'remote_id', 'synced_at', 'is_dirty']),
        );

        final dao = ServiceDao(database);
        final rows = await dao.findAll();
        expect(rows, hasLength(1));
        expect(rows.single.queueCode, 'SRV-001');
        expect(rows.single.customerName, 'Siti Aminah');
        expect(rows.single.status, ServiceStatus.diterima);
        expect(rows.single.dateIn, _now);
        expect(rows.single.photoPath, isNull);
        expect(rows.single.remoteId, isNull);
        expect(rows.single.syncedAt, isNull);
        expect(rows.single.isDirty, isTrue);

        const photoPath = '/data/user/0/id.app/files/foto/srv-002.jpg';
        final inserted = await dao.insert(const ServiceDraft(
          customerName: 'Budi Santoso',
          phone: '081234567890',
          deviceType: DeviceType.laptop,
          brand: 'Lenovo',
          complaint: 'Mati total',
          photoPath: photoPath,
        ));
        expect(inserted.queueCode, 'SRV-002');
        expect(inserted.photoPath, photoPath);
        expect(inserted.remoteId, isNotNull);
      } finally {
        await database.close();
      }
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('database versi 2 naik ke versi 3 tanpa menghapus photo_path', () async {
    final dir = await Directory.systemTemp.createTemp('antrean_migrasi_');
    final path = join(dir.path, 'v2.db');
    try {
      await createLegacyDatabase(path, version: 2);

      final database = AppDatabase(path: path);
      try {
        final db = await database.database;
        expect(await db.getVersion(), 3);

        final rows = await ServiceDao(database).findAll();
        expect(rows.single.photoPath, _legacyPhotoPath);
        expect(rows.single.remoteId, isNull);
        expect(rows.single.syncedAt, isNull);
        expect(rows.single.isDirty, isTrue);
      } finally {
        await database.close();
      }
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
