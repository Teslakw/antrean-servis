import 'enums.dart';

/// Input form servis. Dipakai untuk membuat servis baru dan mengedit data.
///
/// `dateIn` null berarti pakai tanggal hari ini. `estimatedCost` null berarti
/// belum diestimasi.
class ServiceDraft {
  const ServiceDraft({
    required this.customerName,
    required this.phone,
    required this.deviceType,
    required this.brand,
    required this.complaint,
    this.note,
    this.estimatedCost,
    this.photoPath,
    this.dateIn,
  });

  final String customerName;
  final String phone;
  final DeviceType deviceType;
  final String brand;
  final String complaint;
  final String? note;
  final int? estimatedCost;

  /// Path file foto kondisi perangkat. Null berarti belum ada foto.
  final String? photoPath;
  final DateTime? dateIn;
}

/// Satu baris servis seperti yang tersimpan di database.
class Service {
  const Service({
    required this.id,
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
    this.remoteId,
    this.syncedAt,
    this.isDirty = true,
    this.dateDone,
    this.dateTaken,
  });

  final int id;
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

  /// Path file foto kondisi perangkat. Null berarti belum ada foto.
  final String? photoPath;

  /// UUID buatan perangkat untuk mencocokkan baris dengan Supabase.
  final String? remoteId;

  /// Waktu sinkron terakhir, epoch milidetik. Null berarti belum pernah.
  final DateTime? syncedAt;

  /// Benar bila ada perubahan lokal yang belum didorong ke Supabase.
  final bool isDirty;
  final ServiceStatus status;
  final DateTime dateIn;
  final DateTime? dateDone;
  final DateTime? dateTaken;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Selisih hari kalender antara tanggal masuk dan [now].
  int daysSinceDateIn(DateTime now) {
    final start = DateTime(dateIn.year, dateIn.month, dateIn.day);
    final end = DateTime(now.year, now.month, now.day);
    return end.difference(start).inDays;
  }

  /// Servis lewat waktu bila lebih dari 3 hari dan belum selesai.
  bool isOverdue(DateTime now) =>
      !status.isFinished && daysSinceDateIn(now) > 3;

  Service copyWith({
    String? customerName,
    String? phone,
    DeviceType? deviceType,
    String? brand,
    String? complaint,
    String? note,
    int? estimatedCost,
    int? finalCost,
    String? photoPath,
    String? remoteId,
    DateTime? syncedAt,
    bool? isDirty,
    ServiceStatus? status,
    DateTime? dateIn,
    DateTime? dateDone,
    DateTime? dateTaken,
    DateTime? updatedAt,
  }) {
    return Service(
      id: id,
      queueSeq: queueSeq,
      queueCode: queueCode,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      deviceType: deviceType ?? this.deviceType,
      brand: brand ?? this.brand,
      complaint: complaint ?? this.complaint,
      note: note ?? this.note,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      finalCost: finalCost ?? this.finalCost,
      photoPath: photoPath ?? this.photoPath,
      remoteId: remoteId ?? this.remoteId,
      syncedAt: syncedAt ?? this.syncedAt,
      isDirty: isDirty ?? this.isDirty,
      status: status ?? this.status,
      dateIn: dateIn ?? this.dateIn,
      dateDone: dateDone ?? this.dateDone,
      dateTaken: dateTaken ?? this.dateTaken,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Kunci kolom mengikuti skema di docs/DATA-MODEL.md.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'queue_seq': queueSeq,
      'queue_code': queueCode,
      'customer_name': customerName,
      'phone': phone,
      'device_type': deviceType.name,
      'brand': brand,
      'complaint': complaint,
      'note': note,
      'estimated_cost': estimatedCost,
      'final_cost': finalCost,
      'photo_path': photoPath,
      'remote_id': remoteId,
      'synced_at': syncedAt?.millisecondsSinceEpoch,
      'is_dirty': isDirty ? 1 : 0,
      'status': status.name,
      'date_in': dateIn.millisecondsSinceEpoch,
      'date_done': dateDone?.millisecondsSinceEpoch,
      'date_taken': dateTaken?.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory Service.fromMap(Map<String, Object?> map) {
    DateTime readDate(String key) =>
        DateTime.fromMillisecondsSinceEpoch(map[key] as int);

    return Service(
      id: map['id'] as int,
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
      remoteId: map['remote_id'] as String?,
      syncedAt: map['synced_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['synced_at'] as int),
      isDirty: (map['is_dirty'] as int? ?? 1) == 1,
      status: ServiceStatus.fromDb(map['status'] as String),
      dateIn: readDate('date_in'),
      dateDone: map['date_done'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['date_done'] as int),
      dateTaken: map['date_taken'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['date_taken'] as int),
      createdAt: readDate('created_at'),
      updatedAt: readDate('updated_at'),
    );
  }

  @override
  String toString() => 'Service($queueCode, $status, $customerName)';
}
