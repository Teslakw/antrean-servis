import 'package:antrean_servis/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('rupiah tanpa desimal dan pakai titik ribuan', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(1250000), 'Rp 1.250.000');
  });

  test('tanggal singkat bahasa Indonesia', () {
    expect(formatTanggal(DateTime(2026, 11, 27)), '27 Nov 2026');
  });

  test('tanggal lengkap dengan nama hari', () {
    expect(
      formatTanggalLengkap(DateTime(2026, 11, 27)),
      'Jumat, 27 November 2026',
    );
  });

  test('tanggal dan jam memakai pemisah titik', () {
    expect(
      formatTanggalWaktu(DateTime(2026, 11, 27, 14, 5)),
      '27 Nov 2026, 14.05',
    );
  });
}
