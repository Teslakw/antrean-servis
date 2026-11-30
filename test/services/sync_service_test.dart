import 'package:antrean_servis/core/queue_code.dart';
import 'package:antrean_servis/data/app_database.dart';
import 'package:antrean_servis/data/remote/remote_service_record.dart';
import 'package:antrean_servis/data/remote/remote_service_source.dart';
import 'package:antrean_servis/data/service_dao.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/services/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final DateTime _now = DateTime(2026, 11, 30, 10);

ServiceDraft draft({String customerName = 'Budi Santoso'}) {
  return ServiceDraft(
    customerName: customerName,
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Mati total',
    dateIn: _now,
  );
}

class FakeRemote implements RemoteServiceSource {
  FakeRemote({required this.clock});

  final DateTime Function() clock;
  final List<RemoteServiceRecord> rows = [];
  int nextSeq = 1;

  @override
  Future<List<RemoteServiceRecord>> fetchAll() async => List.of(rows);

  @override
  Future<RemoteServiceRecord> push(Service service) async {
    final index = rows.indexWhere((row) => row.clientId == service.remoteId);
    final record = _fromService(
      service,
      queueSeq: index >= 0 ? rows[index].queueSeq : nextSeq++,
      queueCode: index >= 0 ? rows[index].queueCode : null,
      updatedAt: clock(),
    );
    if (index >= 0) {
      rows[index] = record;
    } else {
      rows.add(record);
    }
    return record;
  }

  RemoteServiceRecord _fromService(
    Service service, {
    required int queueSeq,
    required String? queueCode,
    required DateTime updatedAt,
  }) {
    return RemoteServiceRecord(
      clientId: service.remoteId!,
      queueSeq: queueSeq,
      queueCode: queueCode ?? formatQueueCode(queueSeq),
      customerName: service.customerName,
      phone: service.phone,
      deviceType: service.deviceType,
      brand: service.brand,
      complaint: service.complaint,
      note: service.note,
      estimatedCost: service.estimatedCost,
      finalCost: service.finalCost,
      photoPath: service.photoPath,
      status: service.status,
      dateIn: service.dateIn,
      dateDone: service.dateDone,
      dateTaken: service.dateTaken,
      createdAt: service.createdAt,
      updatedAt: updatedAt,
    );
  }
}

RemoteServiceRecord remoteRecord({
  required String clientId,
  required int sequence,
  required DateTime updatedAt,
  String brand = 'Lenovo',
  String customerName = 'Siti Aminah',
  ServiceStatus status = ServiceStatus.diterima,
}) {
  return RemoteServiceRecord(
    clientId: clientId,
    queueSeq: sequence,
    queueCode: formatQueueCode(sequence),
    customerName: customerName,
    phone: '081298765432',
    deviceType: DeviceType.hp,
    brand: brand,
    complaint: 'Layar retak',
    status: status,
    dateIn: _now,
    createdAt: _now,
    updatedAt: updatedAt,
  );
}

void main() {
  late AppDatabase database;
  late ServiceDao dao;
  late FakeRemote remote;
  late SyncService sync;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = AppDatabase(path: inMemoryDatabasePath);
    dao = ServiceDao(database, clock: () => _now);
    remote = FakeRemote(clock: () => _now);
    sync = SyncService(local: dao, remote: remote, clock: () => _now);
  });

  tearDown(() async {
    await database.close();
  });

  test('push mengirim baris dirty dan memakai kode antrean server', () async {
    await dao.insert(draft(customerName: 'Budi'));
    await dao.insert(draft(customerName: 'Siti'));
    remote.nextSeq = 10;

    final result = await sync.sync();

    expect(result.pushed, 2);
    expect(remote.rows, hasLength(2));
    final local = await dao.findAll();
    expect(local.map((service) => service.queueCode), ['SRV-011', 'SRV-010']);
    expect(local.every((service) => !service.isDirty), isTrue);
    expect(local.every((service) => service.syncedAt == _now), isTrue);
    expect(await sync.pendingCount(), 0);
  });

  test('kode antrean remote menaikkan penghitung lokal', () async {
    remote.rows.add(remoteRecord(
      clientId: 'remote-1',
      sequence: 10,
      updatedAt: _now,
    ));

    await sync.sync();
    final local = await dao.insert(draft(customerName: 'Baru'));

    expect(local.queueSeq, greaterThan(10));
  });

  test('pull menambahkan baris remote yang belum ada di lokal', () async {
    remote.rows.add(remoteRecord(
      clientId: 'remote-1',
      sequence: 5,
      updatedAt: _now,
      status: ServiceStatus.dicek,
    ));

    final result = await sync.sync();

    expect(result.pulled, 1);
    final local = await dao.findAll();
    expect(local, hasLength(1));
    expect(local.single.queueCode, 'SRV-005');
    expect(local.single.customerName, 'Siti Aminah');
    expect(local.single.status, ServiceStatus.dicek);
    expect(local.single.remoteId, 'remote-1');
    expect(local.single.isDirty, isFalse);
    expect(await dao.findHistory(local.single.id), hasLength(1));
  });

  test('remote yang lebih baru mengalahkan baris lokal dirty', () async {
    final local = await dao.insert(draft());
    remote.rows.add(remoteRecord(
      clientId: local.remoteId!,
      sequence: 1,
      updatedAt: _now.add(const Duration(hours: 1)),
      brand: 'Asus',
    ));

    final result = await sync.sync();

    expect(result.pulled, 1);
    expect(result.conflicts, 1);
    expect(result.pushed, 0);
    final updated = await dao.findById(local.id);
    expect(updated.brand, 'Asus');
    expect(updated.isDirty, isFalse);
  });

  test('lokal yang lebih baru dipertahankan lalu didorong', () async {
    final local = await dao.insert(draft());
    remote.rows.add(remoteRecord(
      clientId: local.remoteId!,
      sequence: 1,
      updatedAt: _now.subtract(const Duration(hours: 1)),
      brand: 'Asus',
    ));

    final result = await sync.sync();

    expect(result.conflicts, 1);
    expect(result.pushed, 1);
    final updated = await dao.findById(local.id);
    expect(updated.brand, 'Lenovo');
    expect(updated.isDirty, isFalse);
    expect(remote.rows.single.brand, 'Lenovo');
  });

  test('kode antrean server menomori ulang baris sementara yang bentrok',
      () async {
    final provisional = await dao.insert(draft(customerName: 'Lokal'));
    remote.rows.add(remoteRecord(
      clientId: 'remote-1',
      sequence: 1,
      updatedAt: _now,
      customerName: 'Remote',
    ));
    remote.nextSeq = 20;

    final result = await sync.sync();

    final local = await dao.findAll();
    expect(local, hasLength(2));
    expect(local.map((service) => service.queueCode).toSet(), hasLength(2));
    expect(local.map((service) => service.queueSeq).toSet(), hasLength(2));
    final remoteRow =
        local.singleWhere((service) => service.remoteId == 'remote-1');
    expect(remoteRow.customerName, 'Remote');
    expect(remoteRow.queueCode, 'SRV-001');
    final renamed =
        local.singleWhere((service) => service.id == provisional.id);
    expect(renamed.queueCode, isNot('SRV-001'));
    expect(result.pushed, 1);
  });
}
