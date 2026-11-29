import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat('#,##0', 'id_ID');
final DateFormat _tanggal = DateFormat('d MMM yyyy', 'id_ID');
final DateFormat _tanggalBulan = DateFormat('d MMMM yyyy', 'id_ID');
final DateFormat _tanggalLengkap = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
final DateFormat _tanggalWaktu = DateFormat('d MMM yyyy, HH.mm', 'id_ID');
final DateFormat _jam = DateFormat('HH.mm', 'id_ID');

/// Panggil `initializeDateFormatting('id_ID')` sekali di main() sebelum
/// memakai fungsi di file ini.
String formatRupiah(int value) => 'Rp ${_rupiah.format(value)}';

String formatTanggal(DateTime value) => _tanggal.format(value);

String formatTanggalBulan(DateTime value) => _tanggalBulan.format(value);

String formatTanggalLengkap(DateTime value) => _tanggalLengkap.format(value);

/// Contoh: 27 Nov 2026, 14.05
String formatTanggalWaktu(DateTime value) => _tanggalWaktu.format(value);

/// Contoh: 14.05
String formatJam(DateTime value) => _jam.format(value);
