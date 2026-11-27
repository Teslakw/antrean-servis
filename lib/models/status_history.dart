import 'enums.dart';

/// Satu perubahan status. Baris pertama dibuat saat servis masuk.
class StatusHistory {
  const StatusHistory({
    required this.id,
    required this.serviceId,
    required this.toStatus,
    required this.changedAt,
    this.fromStatus,
    this.note,
  });

  final int id;
  final int serviceId;
  final ServiceStatus? fromStatus;
  final ServiceStatus toStatus;
  final DateTime changedAt;
  final String? note;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'from_status': fromStatus?.name,
      'to_status': toStatus.name,
      'changed_at': changedAt.millisecondsSinceEpoch,
      'note': note,
    };
  }

  factory StatusHistory.fromMap(Map<String, Object?> map) {
    return StatusHistory(
      id: map['id'] as int,
      serviceId: map['service_id'] as int,
      fromStatus: map['from_status'] == null
          ? null
          : ServiceStatus.fromDb(map['from_status'] as String),
      toStatus: ServiceStatus.fromDb(map['to_status'] as String),
      changedAt: DateTime.fromMillisecondsSinceEpoch(map['changed_at'] as int),
      note: map['note'] as String?,
    );
  }
}
