import 'package:sqflite/sqflite.dart';

import '../core/queue_code.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../models/status_history.dart';
import 'app_database.dart';
import 'remote/remote_service_record.dart';
import 'remote_id.dart';

/// Hasil menerapkan satu baris remote ke database lokal.
enum ApplyRemoteOutcome {
  /// Baris remote belum ada di lokal, lalu ditambahkan.
  inserted,

  /// Baris lokal diperbarui dari remote yang lebih baru.
  updated,

  /// Baris lokal sedang dirty dan kalah oleh remote yang lebih baru.
  remoteWon,

  /// Baris lokal sedang dirty dan lebih baru, jadi dipertahankan.
  localKept,

  /// Remote tidak lebih baru dan lokal tidak dirty.
  skipped,
}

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

  /// Baris yang punya perubahan lokal dan belum didorong ke Supabase.
  Future<List<Service>> findDirty() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'services',
      where: 'is_dirty = 1',
      orderBy: 'updated_at ASC, id ASC',
    );
    return rows.map(Service.fromMap).toList();
  }

  /// Menerapkan satu baris remote memakai aturan `updated_at` terbaru menang.
  ///
  /// Kode antrean dari server mengalahkan kode sementara baris lokal yang masih
  /// dirty. Baris sementara itu dinomori ulang supaya tidak bentrok.
  Future<ApplyRemoteOutcome> applyRemote(
    RemoteServiceRecord remote, {
    required DateTime syncedAt,
  }) async {
    final db = await _appDatabase.database;
    return db.transaction((txn) async {
      final existing = await txn.query(
        'services',
        where: 'remote_id = ?',
        whereArgs: [remote.clientId],
      );

      if (existing.isNotEmpty) {
        final current = Service.fromMap(existing.first);
        if (!remote.updatedAt.isAfter(current.updatedAt)) {
          return current.isDirty
              ? ApplyRemoteOutcome.localKept
              : ApplyRemoteOutcome.skipped;
        }
        await _renumberProvisionalConflicts(
          txn,
          excludeId: current.id,
          queueCode: remote.queueCode,
          queueSeq: remote.queueSeq,
        );
        await txn.update(
          'services',
          _remoteColumns(remote, syncedAt),
          where: 'id = ?',
          whereArgs: [current.id],
        );
        await _bumpQueueCounter(txn, remote.queueSeq);
        if (current.status != remote.status) {
          await txn.insert(
            'status_history',
            StatusHistory(
              id: 0,
              serviceId: current.id,
              fromStatus: current.status,
              toStatus: remote.status,
              changedAt: remote.updatedAt,
              note: 'Sinkron',
            ).toMap()
              ..remove('id'),
          );
        }
        return current.isDirty
            ? ApplyRemoteOutcome.remoteWon
            : ApplyRemoteOutcome.updated;
      }

      await _renumberProvisionalConflicts(
        txn,
        queueCode: remote.queueCode,
        queueSeq: remote.queueSeq,
      );
      final id = await txn.insert(
        'services',
        Service(
          id: 0,
          queueSeq: remote.queueSeq,
          queueCode: remote.queueCode,
          customerName: remote.customerName,
          phone: remote.phone,
          deviceType: remote.deviceType,
          brand: remote.brand,
          complaint: remote.complaint,
          note: remote.note,
          estimatedCost: remote.estimatedCost,
          finalCost: remote.finalCost,
          photoPath: remote.photoPath,
          remoteId: remote.clientId,
          syncedAt: syncedAt,
          isDirty: false,
          status: remote.status,
          dateIn: remote.dateIn,
          dateDone: remote.dateDone,
          dateTaken: remote.dateTaken,
          createdAt: remote.createdAt,
          updatedAt: remote.updatedAt,
        ).toMap()
          ..remove('id'),
      );
      await _bumpQueueCounter(txn, remote.queueSeq);
      await txn.insert(
        'status_history',
        StatusHistory(
          id: 0,
          serviceId: id,
          toStatus: remote.status,
          changedAt: remote.updatedAt,
          note: 'Sinkron',
        ).toMap()
          ..remove('id'),
      );
      return ApplyRemoteOutcome.inserted;
    });
  }

  /// Menandai baris sudah didorong dan memakai kode antrean dari server.
  Future<void> markSynced(
    int id, {
    required int queueSeq,
    required String queueCode,
    required DateTime syncedAt,
    required DateTime remoteUpdatedAt,
  }) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'services',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isEmpty) throw StateError('Servis tidak ditemukan.');
      final current = Service.fromMap(rows.first);
      if (current.queueSeq != queueSeq || current.queueCode != queueCode) {
        await _renumberProvisionalConflicts(
          txn,
          excludeId: id,
          queueCode: queueCode,
          queueSeq: queueSeq,
        );
      }
      await txn.update(
        'services',
        {
          'queue_seq': queueSeq,
          'queue_code': queueCode,
          'is_dirty': 0,
          'synced_at': syncedAt.millisecondsSinceEpoch,
          'updated_at': remoteUpdatedAt.millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      await _bumpQueueCounter(txn, queueSeq);
    });
  }

  /// Kode dari server bisa lebih besar dari penghitung lokal. Naikkan
  /// `app_meta` supaya insert berikutnya tidak menabrak baris hasil tarikan.
  Future<void> _bumpQueueCounter(Transaction txn, int minimum) async {
    final rows = await txn.query(
      'app_meta',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['last_queue_seq'],
    );
    final last = rows.isEmpty ? 0 : int.parse(rows.first['value'] as String);
    if (last >= minimum) return;
    await txn.insert(
      'app_meta',
      {'key': 'last_queue_seq', 'value': minimum.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Map<String, Object?> _remoteColumns(
    RemoteServiceRecord remote,
    DateTime syncedAt,
  ) {
    return {
      'queue_seq': remote.queueSeq,
      'queue_code': remote.queueCode,
      'customer_name': remote.customerName,
      'phone': remote.phone,
      'device_type': remote.deviceType.name,
      'brand': remote.brand,
      'complaint': remote.complaint,
      'note': remote.note,
      'estimated_cost': remote.estimatedCost,
      'final_cost': remote.finalCost,
      'photo_path': remote.photoPath,
      'status': remote.status.name,
      'date_in': remote.dateIn.millisecondsSinceEpoch,
      'date_done': remote.dateDone?.millisecondsSinceEpoch,
      'date_taken': remote.dateTaken?.millisecondsSinceEpoch,
      'created_at': remote.createdAt.millisecondsSinceEpoch,
      'updated_at': remote.updatedAt.millisecondsSinceEpoch,
      'remote_id': remote.clientId,
      'synced_at': syncedAt.millisecondsSinceEpoch,
      'is_dirty': 0,
    };
  }

  /// Kode antrean server tidak boleh menabrak baris lain. Baris yang masih
  /// dirty memakai nomor sementara, jadi aman dinomori ulang. Baris yang sudah
  /// sinkron dianggap konflik nyata dan menggagalkan sinkronisasi.
  Future<void> _renumberProvisionalConflicts(
    Transaction txn, {
    int? excludeId,
    required String queueCode,
    required int queueSeq,
  }) async {
    final rows = await txn.query(
      'services',
      where: 'id != ? AND (queue_code = ? OR queue_seq = ?)',
      whereArgs: [excludeId ?? -1, queueCode, queueSeq],
    );
    for (final row in rows) {
      final service = Service.fromMap(row);
      if (!service.isDirty) {
        throw StateError(
          'Kode antrean ${service.queueCode} bentrok dengan baris tersinkron.',
        );
      }
      final next = await updateQueueCounter(txn);
      await txn.update(
        'services',
        {'queue_seq': next, 'queue_code': formatQueueCode(next)},
        where: 'id = ?',
        whereArgs: [service.id],
      );
    }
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
