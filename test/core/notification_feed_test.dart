import 'package:antrean_servis/core/notification_feed.dart';
import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Service _service({
  required int id,
  required String code,
  required ServiceStatus status,
  required DateTime dateIn,
  DateTime? dateDone,
  DateTime? dateTaken,
}) {
  return Service(
    id: id,
    queueSeq: id,
    queueCode: code,
    customerName: 'Pelanggan $id',
    phone: '081234567890',
    deviceType: DeviceType.laptop,
    brand: 'Lenovo',
    complaint: 'Keluhan',
    status: status,
    dateIn: dateIn,
    dateDone: dateDone,
    dateTaken: dateTaken,
    createdAt: dateIn,
    updatedAt: dateIn,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  final now = DateTime(2026, 11, 28, 12);

  test('feed membuat event masuk, selesai, diambil, dan lewat waktu',
      () {
    final services = [
      _service(
        id: 1,
        code: 'SRV-001',
        status: ServiceStatus.diterima,
        dateIn: DateTime(2026, 11, 28, 9),
      ),
      _service(
        id: 2,
        code: 'SRV-002',
        status: ServiceStatus.selesai,
        dateIn: DateTime(2026, 11, 25, 9),
        dateDone: DateTime(2026, 11, 26, 10),
      ),
      _service(
        id: 3,
        code: 'SRV-003',
        status: ServiceStatus.diambil,
        dateIn: DateTime(2026, 11, 18, 9),
        dateDone: DateTime(2026, 11, 19, 10),
        dateTaken: DateTime(2026, 11, 20, 11),
      ),
      _service(
        id: 4,
        code: 'SRV-004',
        status: ServiceStatus.diterima,
        dateIn: DateTime(2026, 11, 18, 9),
      ),
    ];

    final items = buildServiceNotifications(services, now);

    expect(items, hasLength(8));
    expect(
      items.map((item) => item.kind),
      containsAll([
        ServiceNotificationKind.received,
        ServiceNotificationKind.done,
        ServiceNotificationKind.taken,
        ServiceNotificationKind.overdue,
      ]),
    );
    expect(
      items.first.occurredAt.isAfter(items[1].occurredAt) ||
          items.first.occurredAt.isAtSameMomentAs(items[1].occurredAt),
      isTrue,
    );
  });

  test('label grup membedakan hari ini, kemarin, dan tanggal', () {
    expect(
      notificationGroupLabel(DateTime(2026, 11, 28, 8), now),
      'Hari ini',
    );
    expect(
      notificationGroupLabel(DateTime(2026, 11, 27, 8), now),
      'Kemarin',
    );
    expect(
      notificationGroupLabel(DateTime(2026, 11, 18, 8), now),
      '18 November 2026',
    );
  });
}
