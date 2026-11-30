import '../../models/enums.dart';

/// Satu baris `services` dari Supabase, dipetakan ke tipe Dart.
class RemoteServiceRecord {
  const RemoteServiceRecord({
    required this.clientId,
    required this.queueSeq,
    required this.queueCode,
    required this.customerName,
    required this.phone,
    required this.deviceType,
    required this.brand,
    required this.complaint,
    required this.status,
    required this.dateIn,
    required this.createdAt,
    required this.updatedAt,
    this.note,
    this.estimatedCost,
    this.finalCost,
    this.photoPath,
    this.dateDone,
    this.dateTaken,
  });

  final String clientId;
  final int queueSeq;
  final String queueCode;
  final String customerName;
  final String phone;
  final DeviceType deviceType;
  final String brand;
  final String complaint;
  final String? note;
  final int? estimatedCost;
  final int? finalCost;
  final String? photoPath;
  final ServiceStatus status;
  final DateTime dateIn;
  final DateTime? dateDone;
  final DateTime? dateTaken;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory RemoteServiceRecord.fromMap(Map<String, dynamic> map) {
    DateTime readDate(String key) => DateTime.parse(map[key] as String);
    DateTime? readNullableDate(String key) {
      final value = map[key];
      return value == null ? null : DateTime.parse(value as String);
    }

    return RemoteServiceRecord(
      clientId: map['client_id'] as String,
      queueSeq: map['queue_seq'] as int,
      queueCode: map['queue_code'] as String,
      customerName: map['customer_name'] as String,
      phone: map['phone'] as String,
      deviceType: DeviceType.fromDb(map['device_type'] as String),
      brand: map['brand'] as String,
      complaint: map['complaint'] as String,
      note: map['note'] as String?,
      estimatedCost: map['estimated_cost'] as int?,
      finalCost: map['final_cost'] as int?,
      photoPath: map['photo_path'] as String?,
      status: ServiceStatus.fromDb(map['status'] as String),
      dateIn: readDate('date_in'),
      dateDone: readNullableDate('date_done'),
      dateTaken: readNullableDate('date_taken'),
      createdAt: readDate('created_at'),
      updatedAt: readDate('updated_at'),
    );
  }
}
