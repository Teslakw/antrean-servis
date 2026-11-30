import 'package:sqflite/sqflite.dart';

import '../core/queue_code.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../models/status_history.dart';
import 'app_database.dart';
import 'remote_id.dart';

/// Akses baris untuk `services`, `status_history`, dan `app_meta`.
///
/// Aturan bisnis status (satu langkah, biaya final wajib, pengisian
/// `date_done`/`date_taken`) dikerjakan di tiket #8.
class ServiceDao {
  ServiceDao(this._appDatabase, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _appDatabase;
  final DateTime Function() _clock;

  Future<List<Service>> findAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query('services', orderBy: 'date_in DESC, id DESC');
    return rows.map(Service.fromMap).toList();
  }

  Future<List<StatusHistory>> findHistory(int serviceId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'status_history',
      where: 'service_id = ?',
      whereArgs: [serviceId],
      orderBy: 'changed_at ASC, id ASC',
    );
    return rows.map(StatusHistory.fromMap).toList();
  }

  /// Satu transaksi: naikkan nomor antrean, insert servis, insert riwayat
  /// pertama. Kalau ada yang gagal, nomor tidak terpakai.
  Future<Service> insert(ServiceDraft draft) async {
    final db = await _appDatabase.database;
    final now = _clock();
    final id = await db.transaction((txn) async {
      final seq = await updateQueueCounter(txn);
      final service = Service(
        id: 0,
        queueSeq: seq,
        queueCode: formatQueueCode(seq),
        customerName: draft.customerName.trim(),
        phone: draft.phone.trim(),
        deviceType: draft.deviceType,
        brand: draft.brand.trim(),
        complaint: draft.complaint.trim(),
        note: draft.note?.trim(),
        estimatedCost: draft.estimatedCost,
        photoPath: draft.photoPath,
        remoteId: newRemoteId(),
        status: ServiceStatus.diterima,
        dateIn: draft.dateIn ?? now,
        createdAt: now,
        updatedAt: now,
      );
      final newId = await txn.insert('services', service.toMap()..remove('id'));
      await txn.insert(
        'status_history',
        StatusHistory(
          id: 0,
          serviceId: newId,
          toStatus: ServiceStatus.diterima,
          changedAt: now,
        ).toMap()
          ..remove('id'),
      );
      return newId;
    });
    return findById(id);
  }

  /// Membaca lalu menaikkan `last_queue_seq`. Dipanggil di dalam transaksi
  /// insert supaya dua penyimpanan bersamaan tidak mendapat nomor yang sama.
  Future<int> updateQueueCounter(DatabaseExecutor db) async {
    final rows = await db.query(
      'app_meta',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['last_queue_seq'],
    );
    final last = rows.isEmpty ? 0 : int.parse(rows.first['value'] as String);
    final next = last + 1;
    await db.insert(
      'app_meta',
      {'key': 'last_queue_seq', 'value': next.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return next;
  }

  /// Menulis status baru beserta satu baris riwayat dalam satu transaksi.
  /// Kolom yang null mempertahankan nilai lama.
  Future<Service> updateStatus(
    int id,
    ServiceStatus toStatus, {
    int? finalCost,
    String? note,
    DateTime? dateDone,
    DateTime? dateTaken,
  }) async {
    final db = await _appDatabase.database;
    final now = _clock();
    await db.transaction((txn) async {
      final current = await _readCurrent(txn, id);
      // Pengaman integritas, dibaca ulang di dalam transaksi: dua aksi yang
      // berdekatan tidak bisa menulis status dan riwayat ganda.
      if (current.status.next != toStatus) {
        throw StateError('Transisi status tidak valid.');
      }
      await txn.update(
        'services',
        {
          'status': toStatus.name,
          'final_cost': finalCost ?? current.finalCost,
          'date_done': (dateDone ?? current.dateDone)?.millisecondsSinceEpoch,
          'date_taken':
              (dateTaken ?? current.dateTaken)?.millisecondsSinceEpoch,
          'is_dirty': 1,
          'updated_at': now.millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.insert(
        'status_history',
        StatusHistory(
          id: 0,
          serviceId: id,
          fromStatus: current.status,
          toStatus: toStatus,
          changedAt: now,
          note: note,
        ).toMap()
          ..remove('id'),
      );
    });
    return findById(id);
  }

  Future<Service> _readCurrent(DatabaseExecutor db, int id) async {
    final rows = await db.query('services', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) throw StateError('Servis tidak ditemukan.');
    return Service.fromMap(rows.first);
  }

  /// Melempar [StateError] bila id tidak ada.
  Future<Service> findById(int id) =>
      _appDatabase.database.then((db) => _readCurrent(db, id));
}
