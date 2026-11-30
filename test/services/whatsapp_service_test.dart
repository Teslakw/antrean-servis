import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/services/whatsapp_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Service _service({
  String customerName = 'Budi Santoso',
  String phone = '081234567890',
  DeviceType deviceType = DeviceType.laptop,
  String queueCode = 'SRV-012',
  int? finalCost = 350000,
}) {
  final now = DateTime(2026, 11, 30, 10);
  return Service(
    id: 1,
    queueSeq: 12,
    queueCode: queueCode,
    customerName: customerName,
    phone: phone,
    deviceType: deviceType,
    brand: 'Asus',
    complaint: 'Tidak mau menyala',
    status: ServiceStatus.selesai,
    dateIn: now,
    dateDone: now,
    createdAt: now,
    updatedAt: now,
    estimatedCost: 300000,
    finalCost: finalCost,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('pesan memuat nama, jenis perangkat, kode, dan biaya final', () {
    expect(
      WhatsAppService.buildMessage(_service()),
      'Halo Budi Santoso, Laptop Anda (SRV-012) sudah selesai dan bisa '
      'diambil. Biaya: Rp 350.000. Terima kasih.',
    );
  });

  test('pesan memakai label HP dan biaya tanpa format jika kosong', () {
    final message = WhatsAppService.buildMessage(
      _service(deviceType: DeviceType.hp, finalCost: null),
    );

    expect(message, contains('HP Anda'));
    expect(message, contains('Biaya: -.'));
  });

  test('nomor 0812 dinormalisasi ke 62 di tautan wa.me', () {
    final uri = WhatsAppService.buildUri(_service());

    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/6281234567890');
    expect(
        uri.queryParameters['text'], WhatsAppService.buildMessage(_service()));
  });

  test('nomor 62812 dan +62812 tetap memakai awalan 62', () {
    expect(
      WhatsAppService.buildUri(_service(phone: '6281234567890')).path,
      '/6281234567890',
    );
    expect(
      WhatsAppService.buildUri(_service(phone: '+62 812-3456-7890')).path,
      '/6281234567890',
    );
  });

  test('nama dan kode berkode khusus ter-encode di tautan', () {
    final uri = WhatsAppService.buildUri(
      _service(customerName: 'Ayu & Budi', queueCode: 'SRV 007'),
    );

    expect(uri.queryParameters['text'], contains('Ayu & Budi'));
    expect(uri.queryParameters['text'], contains('SRV 007'));
    expect(uri.toString(), contains('%26'));
    expect(uri.toString(), isNot(contains(' ')));
  });
}
