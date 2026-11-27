/// Status pengerjaan servis.
///
/// Urutan deklarasi menentukan langkah berikutnya: `next` hanya boleh
/// menghasilkan status setelahnya. Jangan mengubah urutan tanpa memperbarui
/// docs/DATA-MODEL.md dan docs/CONTRACT.md.
enum ServiceStatus {
  diterima('Diterima'),
  dicek('Dicek'),
  dikerjakan('Dikerjakan'),
  selesai('Selesai'),
  diambil('Diambil');

  const ServiceStatus(this.label);

  /// Teks yang tampil di layar.
  final String label;

  /// Status berikutnya, atau null kalau sudah di titik akhir.
  ServiceStatus? get next {
    final nextIndex = index + 1;
    return nextIndex < values.length ? values[nextIndex] : null;
  }

  bool get isFinished =>
      this == ServiceStatus.selesai || this == ServiceStatus.diambil;

  /// Data servis hanya boleh diedit sebelum dikerjakan.
  bool get canEdit => index <= ServiceStatus.dicek.index;

  static ServiceStatus fromDb(String value) => ServiceStatus.values.byName(value);
}

enum DeviceType {
  laptop('Laptop'),
  hp('HP');

  const DeviceType(this.label);

  final String label;

  static DeviceType fromDb(String value) => DeviceType.values.byName(value);
}
