import '../models/enums.dart';
import '../models/service.dart';
import '../models/status_history.dart';
import 'app_database.dart';
import 'service_dao.dart';
import 'service_repository.dart';

/// [ServiceRepository] di atas SQLite lokal. Menggantikan
/// [InMemoryServiceRepository] di `main.dart`.
///
/// Aturan transisi status ditulis hanya di sini. DAO tidak tahu aturan itu,
/// ia hanya menulis baris dan riwayat dalam satu transaksi.
class SqfliteServiceRepository implements ServiceRepository {
  SqfliteServiceRepository(AppDatabase database, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        _dao = ServiceDao(database, clock: clock);

  final ServiceDao _dao;
  final DateTime Function() _clock;

  @override
  Future<List<Service>> findAll() => _dao.findAll();

  @override
  Future<Service> insert(ServiceDraft draft) => _dao.insert(draft);

  @override
  Future<Service> advanceStatus(int id, {int? finalCost}) async {
    final current = await _dao.findById(id);
    final next = current.status.next;
    if (next == null) throw StateError('Status sudah di titik akhir.');
    if (next == ServiceStatus.selesai && finalCost == null) {
      throw ArgumentError('Biaya final wajib diisi.');
    }

    final now = _clock();
    return _dao.updateStatus(
      id,
      next,
      finalCost: finalCost,
      dateDone: next == ServiceStatus.selesai ? now : null,
      dateTaken: next == ServiceStatus.diambil ? now : null,
    );
  }

  @override
  Future<List<StatusHistory>> historyFor(int serviceId) =>
      _dao.findHistory(serviceId);
}
