import '../models/enums.dart';
import '../models/service.dart';
import '../models/status_history.dart';

/// Kontrak data yang dipakai [ServiceProvider].
///
/// Versi sqflite dibuat di tiket #9 dan wajib mengikuti interface ini.
abstract class ServiceRepository {
  Future<List<Service>> findAll();

  Future<Service> insert(ServiceDraft draft);

  /// Memajukan status satu langkah dan menulis riwayat.
  ///
  /// Melempar [StateError] kalau status sudah `Diambil`, dan [ArgumentError]
  /// kalau status tujuan `Selesai` tanpa [finalCost].
  Future<Service> advanceStatus(int id, {int? finalCost});

  Future<List<StatusHistory>> historyFor(int serviceId);
}

/// Implementasi sementara untuk pengembangan layar.
///
/// Data hilang saat aplikasi ditutup. Jangan dipakai di rilis.
class InMemoryServiceRepository implements ServiceRepository {
  InMemoryServiceRepository({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final List<Service> _services = [];
  final List<StatusHistory> _history = [];
  int _nextId = 1;
  int _nextSeq = 1;
  int _nextHistoryId = 1;

  /// Enam data contoh, termasuk dua yang lewat waktu.
  factory InMemoryServiceRepository.seeded({DateTime Function()? clock}) {
    final repo = InMemoryServiceRepository(clock: clock);
    final now = repo._clock();
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    repo._seed(
      customerName: 'Budi Santoso',
      phone: '081234567890',
      deviceType: DeviceType.laptop,
      brand: 'Lenovo',
      complaint: 'Mati total setelah kena air',
      estimatedCost: 350000,
      status: ServiceStatus.diterima,
      dateIn: daysAgo(6),
    );
    repo._seed(
      customerName: 'Siti Aminah',
      phone: '081298765432',
      deviceType: DeviceType.hp,
      brand: 'Samsung',
      complaint: 'Layar retak setelah jatuh',
      estimatedCost: 275000,
      status: ServiceStatus.dicek,
      dateIn: daysAgo(2),
    );
    repo._seed(
      customerName: 'Andi Pratama',
      phone: '085712345678',
      deviceType: DeviceType.laptop,
      brand: 'Asus',
      complaint: 'Kipas berisik dan panas',
      estimatedCost: 200000,
      status: ServiceStatus.dikerjakan,
      dateIn: daysAgo(4),
    );
    repo._seed(
      customerName: 'Rina Wulandari',
      phone: '081345678901',
      deviceType: DeviceType.hp,
      brand: 'Xiaomi',
      complaint: 'Baterai cepat habis',
      estimatedCost: 200000,
      finalCost: 180000,
      status: ServiceStatus.selesai,
      dateIn: daysAgo(5),
      dateDone: daysAgo(1),
    );
    repo._seed(
      customerName: 'Joko Susilo',
      phone: '081456789012',
      deviceType: DeviceType.laptop,
      brand: 'HP',
      complaint: 'Tidak mau menyala',
      estimatedCost: 450000,
      finalCost: 450000,
      status: ServiceStatus.diambil,
      dateIn: daysAgo(7),
      dateDone: daysAgo(3),
      dateTaken: daysAgo(2),
    );
    repo._seed(
      customerName: 'Dewi Lestari',
      phone: '081567890123',
      deviceType: DeviceType.laptop,
      brand: 'Acer',
      complaint: 'Keyboard tidak berfungsi',
      status: ServiceStatus.diterima,
      dateIn: now,
    );
    return repo;
  }

  void _seed({
    required String customerName,
    required String phone,
    required DeviceType deviceType,
    required String brand,
    required String complaint,
    required ServiceStatus status,
    required DateTime dateIn,
    int? estimatedCost,
    int? finalCost,
    DateTime? dateDone,
    DateTime? dateTaken,
  }) {
    final now = _clock();
    final seq = _nextSeq++;
    final service = Service(
      id: _nextId++,
      queueSeq: seq,
      queueCode: 'SRV-${seq.toString().padLeft(3, '0')}',
      customerName: customerName,
      phone: phone,
      deviceType: deviceType,
      brand: brand,
      complaint: complaint,
      estimatedCost: estimatedCost,
      finalCost: finalCost,
      status: status,
      dateIn: dateIn,
      dateDone: dateDone,
      dateTaken: dateTaken,
      createdAt: dateIn,
      updatedAt: now,
    );
    _services.add(service);

    ServiceStatus? from;
    for (final step in ServiceStatus.values) {
      if (step.index > status.index) break;
      _history.add(
        StatusHistory(
          id: _nextHistoryId++,
          serviceId: service.id,
          fromStatus: from,
          toStatus: step,
          changedAt: step == status ? now : dateIn,
        ),
      );
      from = step;
    }
  }

  @override
  Future<List<Service>> findAll() async {
    final result = [..._services]
      ..sort((a, b) {
        final byDate = b.dateIn.compareTo(a.dateIn);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return result;
  }

  @override
  Future<Service> insert(ServiceDraft draft) async {
    final now = _clock();
    final seq = _nextSeq++;
    final service = Service(
      id: _nextId++,
      queueSeq: seq,
      queueCode: 'SRV-${seq.toString().padLeft(3, '0')}',
      customerName: draft.customerName.trim(),
      phone: draft.phone.trim(),
      deviceType: draft.deviceType,
      brand: draft.brand.trim(),
      complaint: draft.complaint.trim(),
      note: draft.note?.trim(),
      estimatedCost: draft.estimatedCost,
      status: ServiceStatus.diterima,
      dateIn: draft.dateIn ?? now,
      createdAt: now,
      updatedAt: now,
    );
    _services.add(service);
    _history.add(
      StatusHistory(
        id: _nextHistoryId++,
        serviceId: service.id,
        toStatus: ServiceStatus.diterima,
        changedAt: now,
      ),
    );
    return service;
  }

  @override
  Future<Service> advanceStatus(int id, {int? finalCost}) async {
    final index = _services.indexWhere((service) => service.id == id);
    if (index == -1) throw StateError('Servis tidak ditemukan.');
    final current = _services[index];
    final next = current.status.next;
    if (next == null) throw StateError('Status sudah di titik akhir.');
    if (next == ServiceStatus.selesai && finalCost == null) {
      throw ArgumentError('Biaya final wajib diisi.');
    }

    final now = _clock();
    final updated = current.copyWith(
      status: next,
      finalCost: next == ServiceStatus.selesai ? finalCost : current.finalCost,
      dateDone: next == ServiceStatus.selesai ? now : current.dateDone,
      dateTaken: next == ServiceStatus.diambil ? now : current.dateTaken,
      updatedAt: now,
    );
    _services[index] = updated;
    _history.add(
      StatusHistory(
        id: _nextHistoryId++,
        serviceId: id,
        fromStatus: current.status,
        toStatus: next,
        changedAt: now,
      ),
    );
    return updated;
  }

  @override
  Future<List<StatusHistory>> historyFor(int serviceId) async {
    final rows = _history.where((row) => row.serviceId == serviceId).toList()
      ..sort((a, b) => a.changedAt.compareTo(b.changedAt));
    return rows;
  }
}
