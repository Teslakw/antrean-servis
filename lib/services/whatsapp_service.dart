import 'package:url_launcher/url_launcher.dart';

import '../core/formatters.dart';
import '../core/validators.dart';
import '../models/service.dart';

/// Menyusun pesan "perangkat selesai" dan membuka WhatsApp.
class WhatsAppService {
  WhatsAppService._();

  /// Pesan siap kirim sesuai template di docs/PRD.md bagian 11.1.
  static String buildMessage(Service service) {
    final cost = service.finalCost;
    final costText = cost == null ? '-' : formatRupiah(cost);
    return 'Halo ${service.customerName}, ${service.deviceType.label} Anda '
        '(${service.queueCode}) sudah selesai dan bisa diambil. '
        'Biaya: $costText. Terima kasih.';
  }

  /// Tautan `wa.me` dengan nomor yang sudah dinormalisasi ke `62`.
  static Uri buildUri(Service service) {
    final phone = normalizePhoneForWhatsApp(service.phone);
    return Uri.https('wa.me', '/$phone', {'text': buildMessage(service)});
  }

  /// Membuka WhatsApp. Mengembalikan `false` bila aplikasi tidak bisa dibuka,
  /// supaya layar bisa menampilkan pesan dan tombol salin.
  static Future<bool> open(Service service) async {
    try {
      return await launchUrl(
        buildUri(service),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      return false;
    }
  }
}
