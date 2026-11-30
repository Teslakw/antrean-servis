import 'package:antrean_servis/models/enums.dart';
import 'package:antrean_servis/models/service.dart';
import 'package:antrean_servis/services/receipt_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('buildPdf menghasilkan PDF dari data servis', () async {
    final service = Service(
      id: 7,
      queueSeq: 7,
      queueCode: 'SRV-007',
      customerName: 'Budi Santoso',
      phone: '081234567890',
      deviceType: DeviceType.laptop,
      brand: 'Lenovo',
      complaint: 'Tidak bisa menyala',
      estimatedCost: 350000,
      finalCost: 375000,
      status: ServiceStatus.selesai,
      dateIn: DateTime(2026, 11, 27),
      dateDone: DateTime(2026, 11, 29),
      createdAt: DateTime(2026, 11, 27),
      updatedAt: DateTime(2026, 11, 29),
    );

    final bytes = await ReceiptService.buildPdf(service);

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
