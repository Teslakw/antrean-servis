import 'package:antrean_servis/core/queue_code.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:flutter_test/flutter_test.dart';

Service buildService({
  ServiceStatus status = ServiceStatus.dikerjakan,
  DateTime? dateIn,
  String? photoPath,
}) {
  final start = dateIn ?? DateTime(2026, 11, 24);
  return Service(
    id: 1,
    queueSeq: 1,
    queueCode: 'SRV-001',
    customerName: 'Budi Santoso',
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Mati total',
    photoPath: photoPath,
    status: status,
    dateIn: start,
    createdAt: start,
    updatedAt: start,
  );
}

void main() {
  group('formatQueueCode', () {
    test('tiga digit minimal', () {
      expect(formatQueueCode(1), 'SRV-001');
      expect(formatQueueCode(999), 'SRV-999');
    });

    test('lebih dari 999 menjadi empat digit', () {
      expect(formatQueueCode(1000), 'SRV-1000');
    });
  });

  group('isOverdue', () {
    test('hari ke-3 belum lewat waktu', () {
      final service = buildService();
      expect(service.isOverdue(DateTime(2026, 11, 27, 23, 59)), isFalse);
    });

    test('hari ke-4 lewat waktu', () {
      final service = buildService();
      expect(service.isOverdue(DateTime(2026, 11, 28)), isTrue);
    });

    test('status selesai tidak pernah lewat waktu', () {
      final service = buildService(status: ServiceStatus.selesai);
      expect(service.isOverdue(DateTime(2026, 12, 30)), isFalse);
    });
  });

  group('status', () {
    test('hanya maju satu langkah', () {
      expect(ServiceStatus.diterima.next, ServiceStatus.dicek);
      expect(ServiceStatus.dicek.next, ServiceStatus.dikerjakan);
      expect(ServiceStatus.dikerjakan.next, ServiceStatus.selesai);
      expect(ServiceStatus.selesai.next, ServiceStatus.diambil);
      expect(ServiceStatus.diambil.next, isNull);
    });

    test('data hanya bisa diedit sebelum dikerjakan', () {
      expect(ServiceStatus.diterima.canEdit, isTrue);
      expect(ServiceStatus.dicek.canEdit, isTrue);
      expect(ServiceStatus.dikerjakan.canEdit, isFalse);
    });
  });

  group('toMap dan fromMap', () {
    test('bolak-balik mempertahankan nilai', () {
      final service = buildService();
      final restored = Service.fromMap(service.toMap());
      expect(restored.id, service.id);
      expect(restored.queueCode, service.queueCode);
      expect(restored.customerName, service.customerName);
      expect(restored.deviceType, service.deviceType);
      expect(restored.status, service.status);
      expect(restored.dateIn, service.dateIn);
    });

    test('photoPath ikut tersimpan dan terbaca kembali', () {
      final service =
          buildService(photoPath: '/data/user/0/app/foto/srv-001.jpg');
      final restored = Service.fromMap(service.toMap());

      expect(restored.photoPath, '/data/user/0/app/foto/srv-001.jpg');
    });

    test('photoPath null tetap null setelah bolak-balik', () {
      final service = buildService();
      final restored = Service.fromMap(service.toMap());

      expect(restored.photoPath, isNull);
    });

    test('field sinkron ikut tersimpan dan terbaca kembali', () {
      final syncedAt = DateTime(2026, 11, 30, 11, 5);
      final service = buildService().copyWith(
        remoteId: '0f8fad5b-d9cb-469f-a165-70867728950e',
        syncedAt: syncedAt,
        isDirty: false,
      );
      final restored = Service.fromMap(service.toMap());

      expect(restored.remoteId, '0f8fad5b-d9cb-469f-a165-70867728950e');
      expect(restored.syncedAt, syncedAt);
      expect(restored.isDirty, isFalse);
    });

    test('baris lama tanpa kolom sinkron dianggap dirty', () {
      final map = buildService().toMap()
        ..remove('remote_id')
        ..remove('synced_at')
        ..remove('is_dirty');
      final restored = Service.fromMap(map);

      expect(restored.remoteId, isNull);
      expect(restored.syncedAt, isNull);
      expect(restored.isDirty, isTrue);
    });
  });
}
