import 'package:antrean_servis/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validatePhone', () {
    test('menolak kosong', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone(null), isNotNull);
    });

    test('menolak kurang dari 10 digit', () {
      expect(validatePhone('081234567'), isNotNull);
    });

    test('menerima 10 sampai 13 digit', () {
      expect(validatePhone('0812345678'), isNull);
      expect(validatePhone('0812345678901'), isNull);
    });

    test('menolak lebih dari 13 digit', () {
      expect(validatePhone('08123456789012'), isNotNull);
    });

    test('menolak huruf dan spasi', () {
      expect(validatePhone('0812abc890'), isNotNull);
      expect(validatePhone('0812 3456 78'), isNotNull);
    });
  });

  group('validateComplaint', () {
    test('menolak kosong dan spasi saja', () {
      expect(validateComplaint(''), isNotNull);
      expect(validateComplaint('   '), isNotNull);
    });

    test('menerima keluhan biasa', () {
      expect(validateComplaint('Layar retak'), isNull);
    });
  });

  group('validateEstimatedCost', () {
    test('kosong diperbolehkan', () {
      expect(validateEstimatedCost(''), isNull);
    });

    test('nol diperbolehkan', () {
      expect(validateEstimatedCost('0'), isNull);
    });

    test('negatif ditolak', () {
      expect(validateEstimatedCost('-1'), isNotNull);
    });

    test('selain angka ditolak', () {
      expect(validateEstimatedCost('12a'), isNotNull);
    });
  });

  group('validateFinalCost', () {
    test('null ditolak karena biaya final wajib saat selesai', () {
      expect(validateFinalCost(null), isNotNull);
    });

    test('nol diterima', () {
      expect(validateFinalCost(0), isNull);
    });

    test('negatif ditolak', () {
      expect(validateFinalCost(-1), isNotNull);
    });
  });

  group('validateDateIn', () {
    final now = DateTime(2026, 11, 27);

    test('hari ini diterima', () {
      expect(validateDateIn(now, now), isNull);
    });

    test('besok ditolak', () {
      expect(validateDateIn(DateTime(2026, 11, 28), now), isNotNull);
    });
  });

  group('normalizePhoneForWhatsApp', () {
    test('08 menjadi 62', () {
      expect(normalizePhoneForWhatsApp('081234567890'), '6281234567890');
    });

    test('62 tetap', () {
      expect(normalizePhoneForWhatsApp('6281234567890'), '6281234567890');
    });

    test('plus dan tanda hubung dibuang', () {
      expect(normalizePhoneForWhatsApp('+62 812-3456-7890'), '6281234567890');
    });

    test('awalan 8 ditambah 62', () {
      expect(normalizePhoneForWhatsApp('81234567890'), '6281234567890');
    });
  });

  group('parseRupiah', () {
    test('kosong menjadi null', () {
      expect(parseRupiah(''), isNull);
    });

    test('titik dibuang', () {
      expect(parseRupiah('1.250.000'), 1250000);
    });
  });
}
