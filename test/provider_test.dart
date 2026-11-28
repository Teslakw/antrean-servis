import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingRepository extends InMemoryServiceRepository {
  @override
  Future<List<Service>> findAll() async {
    throw StateError('gagal memuat');
  }
}

void main() {
  final clock = DateTime(2026, 11, 27, 9);

  ServiceProvider buildProvider() {
    return ServiceProvider(InMemoryServiceRepository.seeded(clock: () => clock));
  }

  test('memuat enam data contoh', () async {
    final provider = buildProvider();
    await provider.load();
    expect(provider.state, LoadState.ready);
    expect(provider.items.length, 6);
  });

  test('pencarian nama dan kode antrean tidak peka huruf besar', () async {
    final provider = buildProvider();
    await provider.load();

    provider.setQuery('BUDI');
    expect(provider.items.length, 1);
    expect(provider.items.single.queueCode, 'SRV-001');

    provider.setQuery('srv-001');
    expect(provider.items.length, 1);
  });

  test('filter status berlaku bersama pencarian', () async {
    final provider = buildProvider();
    await provider.load();

    provider.setFilter(ServiceStatus.diterima);
    expect(provider.items.length, 2);

    provider.setQuery('dewi');
    expect(provider.items.length, 1);

    provider.setFilter(null);
    expect(provider.items.length, 1);
  });

  test('ringkasan memakai tanggal masuk, selesai, dan diambil', () async {
    final provider = buildProvider();
    await provider.load();

    final summary = provider.summaryFor(clock);
    expect(summary.inCount, 1);
    expect(summary.doneCount, 0);
    expect(summary.revenue, 0);

    await provider.advanceStatus(4);
    final afterTaken = provider.summaryFor(clock);
    expect(afterTaken.revenue, 180000);
  });

  test('nomor berikutnya melanjutkan urutan', () async {
    final provider = buildProvider();
    await provider.load();
    expect(provider.nextQueueCode, 'SRV-007');
  });

  test('load gagal mengisi keadaan error dan pesan pengguna', () async {
    final provider = ServiceProvider(_FailingRepository());
    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.load();

    expect(provider.state, LoadState.error);
    expect(provider.errorMessage, 'Data gagal dimuat. Coba lagi.');
    expect(provider.items, isEmpty);
    expect(notifications, 2);
  });

  test('findById menemukan servis tanpa terpengaruh filter', () async {
    final provider = buildProvider();
    await provider.load();

    provider.setQuery('tidak-ada');
    provider.setFilter(ServiceStatus.diambil);
    expect(provider.items, isEmpty);

    expect(provider.findById(1)?.customerName, 'Budi Santoso');
    expect(provider.findById(999), isNull);
  });

  test('ringkasan ikut berubah setelah status maju', () async {
    final provider = buildProvider();
    await provider.load();

    expect(provider.summaryFor(clock).doneCount, 0);
    expect(provider.summaryFor(clock).revenue, 0);

    await provider.advanceStatus(3, finalCost: 210000);
    final selesai = provider.summaryFor(clock);
    expect(selesai.doneCount, 1);
    expect(selesai.revenue, 0);

    await provider.advanceStatus(3);
    expect(provider.summaryFor(clock).revenue, 210000);
  });
}
