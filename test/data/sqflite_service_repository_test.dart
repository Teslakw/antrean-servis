import 'dart:io';

import 'package:antrean_servis/data/app_database.dart';
import 'package:antrean_servis/data/sqflite_service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final DateTime _now = DateTime(2026, 11, 28, 10);

ServiceDraft draft({DateTime? dateIn}) {
  return ServiceDraft(
    customerName: 'Budi Santoso',
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Mati total',
    dateIn: dateIn,
  );
}

void main() {
  late AppDatabase database;
  late SqfliteServiceRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = AppDatabase(path: inMemoryDatabasePath);
    repository = SqfliteServiceRepository(database, clock: () => _now);
  });

  tearDown(() async {
    await database.close();
  });

  test('findAll mengurutkan dateIn terbaru lalu id terbesar', () async {
    final oldest =
        await repository.insert(draft(dateIn: DateTime(2026, 11, 20)));
    final sameDay1 =
        await repository.insert(draft(dateIn: DateTime(2026, 11, 25)));
    final sameDay2 =
        await repository.insert(draft(dateIn: DateTime(2026, 11, 25)));
    final newest =
        await repository.insert(draft(dateIn: DateTime(2026, 11, 27)));

    expect(
      (await repository.findAll()).map((s) => s.id).toList(),
      [newest.id, sameDay2.id, sameDay1.id, oldest.id],
    );
  });

  test('insert memberi kode antrean dan riwayat pertama', () async {
    final service = await repository.insert(draft());

    expect(service.queueCode, 'SRV-001');
    expect(service.status, ServiceStatus.diterima);
    final history = await repository.historyFor(service.id);
    expect(history, hasLength(1));
    expect(history.single.fromStatus, isNull);
    expect(history.single.toStatus, ServiceStatus.diterima);
  });

  test('advanceStatus maju satu langkah sampai diambil dan mengisi tanggal',
      () async {
    final service = await repository.insert(draft());

    await repository.advanceStatus(service.id);
    await repository.advanceStatus(service.id);
    final done = await repository.advanceStatus(service.id, finalCost: 250000);
    expect(done.status, ServiceStatus.selesai);
    expect(done.finalCost, 250000);
    expect(done.dateDone, _now);
    expect(done.dateTaken, isNull);

    final taken = await repository.advanceStatus(service.id);
    expect(taken.status, ServiceStatus.diambil);
    expect(taken.dateTaken, _now);
    expect(taken.dateDone, _now);
    expect(taken.updatedAt, _now);

    final history = await repository.historyFor(service.id);
    expect(history, hasLength(5));
    expect(history.map((h) => h.toStatus), ServiceStatus.values);
    expect(history.first.fromStatus, isNull);
    expect(history.last.fromStatus, ServiceStatus.selesai);
  });

  test('advanceStatus menolak servis yang sudah diambil', () async {
    final service = await repository.insert(draft());
    await repository.advanceStatus(service.id);
    await repository.advanceStatus(service.id);
    await repository.advanceStatus(service.id, finalCost: 250000);
    await repository.advanceStatus(service.id);

    await expectLater(
      repository.advanceStatus(service.id),
      throwsA(isA<StateError>()),
    );
    expect((await repository.historyFor(service.id)), hasLength(5));
  });

  test('advanceStatus ke selesai tanpa biaya final ditolak', () async {
    final service = await repository.insert(draft());
    await repository.advanceStatus(service.id);
    await repository.advanceStatus(service.id);

    await expectLater(
      repository.advanceStatus(service.id),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      (await repository.findAll()).single.status,
      ServiceStatus.dikerjakan,
    );
  });

  test('advanceStatus pada id yang tidak ada melempar StateError', () async {
    await expectLater(
      repository.advanceStatus(999),
      throwsA(isA<StateError>()),
    );
  });

  test('galat database diteruskan, tidak ditelan repository', () async {
    // Path menunjuk folder, bukan file, sehingga SQLite menolak membukanya.
    final broken = SqfliteServiceRepository(
      AppDatabase(path: Directory.systemTemp.path),
    );

    await expectLater(broken.findAll(), throwsA(anything));
  });
}
