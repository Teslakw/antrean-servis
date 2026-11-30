import 'dart:io';

import 'package:antrean_servis/data/app_database.dart';
import 'package:antrean_servis/data/sqflite_service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final DateTime _now = DateTime(2026, 11, 28, 10);

ServiceDraft draft({DateTime? dateIn, String? photoPath}) {
  return ServiceDraft(
    customerName: 'Budi Santoso',
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Mati total',
    photoPath: photoPath,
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

  test('insert menyimpan photoPath dan findAll membacanya kembali', () async {
    const photoPath = '/data/user/0/id.app/files/foto/srv-001.jpg';
    final service = await repository.insert(draft(photoPath: photoPath));

    expect(service.photoPath, photoPath);
    expect((await repository.findAll()).single.photoPath, photoPath);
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

  test('transaksi gagal membatalkan update status dan riwayat', () async {
    final service = await repository.insert(draft());
    await repository.advanceStatus(service.id);
    await repository.advanceStatus(service.id);
    final before = (await repository.findAll()).single;
    final historyBefore = await repository.historyFor(service.id);

    // final_cost negatif melanggar CHECK, sehingga update di dalam transaksi
    // gagal setelah validasi repository lolos.
    await expectLater(
      repository.advanceStatus(service.id, finalCost: -1),
      throwsA(isA<DatabaseException>()),
    );

    final after = (await repository.findAll()).single;
    expect(after.status, before.status);
    expect(after.dateDone, isNull);
    expect(after.dateTaken, isNull);
    expect(after.finalCost, before.finalCost);
    expect(after.updatedAt, before.updatedAt);
    expect(await repository.historyFor(service.id),
        hasLength(historyBefore.length));
  });

  test('historyFor mengurutkan changedAt dari lama ke baru', () async {
    var tick = 0;
    final ticking = SqfliteServiceRepository(
      database,
      clock: () => _now.add(Duration(minutes: tick++)),
    );
    final service = await ticking.insert(draft());
    await ticking.advanceStatus(service.id);
    await ticking.advanceStatus(service.id);
    await ticking.advanceStatus(service.id, finalCost: 250000);
    await ticking.advanceStatus(service.id);

    final history = await ticking.historyFor(service.id);
    expect(history, hasLength(5));
    for (var i = 1; i < history.length; i++) {
      expect(
        history[i].changedAt.isAfter(history[i - 1].changedAt),
        isTrue,
        reason: 'baris $i harus lebih baru dari baris ${i - 1}',
      );
    }
  });

  test('galat database diteruskan, tidak ditelan repository', () async {
    // Path menunjuk folder, bukan file, sehingga SQLite menolak membukanya.
    final broken = SqfliteServiceRepository(
      AppDatabase(path: Directory.systemTemp.path),
    );

    await expectLater(broken.findAll(), throwsA(anything));
  });
}
