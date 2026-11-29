import '../models/service.dart';
import 'formatters.dart';

enum ServiceNotificationKind { received, done, taken, overdue }

/// Satu aktivitas servis yang ditampilkan di halaman Notifikasi.
class ServiceNotification {
  const ServiceNotification({
    required this.key,
    required this.service,
    required this.kind,
    required this.occurredAt,
  });

  final String key;
  final Service service;
  final ServiceNotificationKind kind;
  final DateTime occurredAt;
}

/// Membuat feed dari tanggal yang tersimpan di servis.
///
/// Satu servis bisa menghasilkan beberapa event: masuk, selesai, diambil,
/// dan lewat waktu. Urutan hasil selalu terbaru lebih dulu.
List<ServiceNotification> buildServiceNotifications(
  List<Service> services,
  DateTime now,
) {
  final items = <ServiceNotification>[];

  for (final service in services) {
    items.add(
      ServiceNotification(
        key: 'received-${service.id}',
        service: service,
        kind: ServiceNotificationKind.received,
        occurredAt: service.dateIn,
      ),
    );

    if (service.dateDone != null) {
      items.add(
        ServiceNotification(
          key: 'done-${service.id}',
          service: service,
          kind: ServiceNotificationKind.done,
          occurredAt: service.dateDone!,
        ),
      );
    }

    if (service.dateTaken != null) {
      items.add(
        ServiceNotification(
          key: 'taken-${service.id}',
          service: service,
          kind: ServiceNotificationKind.taken,
          occurredAt: service.dateTaken!,
        ),
      );
    }

    if (service.isOverdue(now)) {
      final dayIn = DateTime(
        service.dateIn.year,
        service.dateIn.month,
        service.dateIn.day,
      );
      items.add(
        ServiceNotification(
          key: 'overdue-${service.id}-${service.dateIn.millisecondsSinceEpoch}',
          service: service,
          kind: ServiceNotificationKind.overdue,
          occurredAt: dayIn.add(const Duration(days: 4)),
        ),
      );
    }
  }

  items.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  return items;
}

/// Label waktu relatif untuk header feed.
String notificationGroupLabel(DateTime value, DateTime now) {
  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  if (sameDay(value, now)) {
    return 'Hari ini';
  }

  final yesterday = DateTime(now.year, now.month, now.day)
      .subtract(const Duration(days: 1));
  if (sameDay(value, yesterday)) {
    return 'Kemarin';
  }

  return formatTanggalBulan(value);
}
