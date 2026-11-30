import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Skema versi 2, disalin dari docs/DATA-MODEL.md.
const List<String> _schema = [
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
    photo_path      TEXT,
    remote_id       TEXT,
    synced_at       INTEGER,
    is_dirty        INTEGER NOT NULL DEFAULT 1,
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
  'CREATE UNIQUE INDEX idx_services_remote_id ON services(remote_id) WHERE remote_id IS NOT NULL',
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

/// Pembuka database lokal. Satu instance per aplikasi, ditutup lewat [close].
class AppDatabase {
  AppDatabase({this.path});

  /// Null berarti lokasi bawaan platform. Test memakai path sendiri.
  final String? path;
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final db = await openDatabase(
      path ?? join(await getDatabasesPath(), 'antrean_servis.db'),
      version: 3,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        for (final sql in _schema) {
          await db.execute(sql);
        }
        await db.insert('app_meta', {
          'key': 'last_queue_seq',
          'value': '0',
        });
      },
      onUpgrade: (db, oldVersion, _) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE services ADD COLUMN photo_path TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE services ADD COLUMN remote_id TEXT');
          await db.execute('ALTER TABLE services ADD COLUMN synced_at INTEGER');
          await db.execute(
            'ALTER TABLE services ADD COLUMN is_dirty INTEGER NOT NULL DEFAULT 1',
          );
          await db.execute(
            'CREATE UNIQUE INDEX idx_services_remote_id '
            'ON services(remote_id) WHERE remote_id IS NOT NULL',
          );
        }
      },
    );
    return _db = db;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
