final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

String? validateCustomerName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Nama pelanggan wajib diisi.';
  if (name.length > 60) return 'Nama pelanggan maksimal 60 karakter.';
  return null;
}

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Nomor HP wajib diisi.';
  if (!_digitsOnly.hasMatch(phone)) return 'Nomor HP hanya boleh berisi angka.';
  if (phone.length < 10 || phone.length > 13) {
    return 'Nomor HP harus 10 sampai 13 digit.';
  }
  return null;
}

String? validateBrand(String? value) {
  final brand = value?.trim() ?? '';
  if (brand.isEmpty) return 'Merek perangkat wajib diisi.';
  if (brand.length > 50) return 'Merek maksimal 50 karakter.';
  return null;
}

String? validateComplaint(String? value) {
  final complaint = value?.trim() ?? '';
  if (complaint.isEmpty) return 'Keluhan wajib diisi.';
  if (complaint.length > 500) return 'Keluhan maksimal 500 karakter.';
  return null;
}

/// Estimasi biaya boleh kosong. Biaya final wajib sebelum status Selesai.
String? validateEstimatedCost(String? value) {
  final cost = value?.trim() ?? '';
  if (cost.isEmpty) return null;
  if (cost.startsWith('-')) return 'Biaya tidak boleh negatif.';
  if (!_digitsOnly.hasMatch(cost)) return 'Biaya hanya boleh berisi angka.';
  return null;
}

String? validateFinalCost(int? value) {
  if (value == null) return 'Isi biaya final sebelum menandai selesai.';
  if (value < 0) return 'Biaya tidak boleh negatif.';
  return null;
}

String? validateDateIn(DateTime? value, DateTime now) {
  if (value == null) return 'Tanggal masuk wajib diisi.';
  final date = DateTime(value.year, value.month, value.day);
  final today = DateTime(now.year, now.month, now.day);
  if (date.isAfter(today)) {
    return 'Tanggal masuk tidak boleh lewat dari hari ini.';
  }
  return null;
}

/// Angka rupiah dari input form. Null kalau tidak ada angka.
int? parseRupiah(String value) {
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

/// `wa.me` hanya menerima format kode negara tanpa tanda plus.
/// 0812... dan +62812... sama-sama menjadi 62812...
String normalizePhoneForWhatsApp(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('62')) return digits;
  if (digits.startsWith('0')) return '62${digits.substring(1)}';
  if (digits.startsWith('8')) return '62$digits';
  return digits;
}
