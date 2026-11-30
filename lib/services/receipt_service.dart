import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/formatters.dart';
import '../models/service.dart';

/// Nota servis satu halaman. Identitas bengkel masih placeholder.
class ReceiptService {
  ReceiptService._();

  static Future<Uint8List> buildPdf(Service service) async {
    final document = pw.Document();

    pw.Widget line(String label, String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 7),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 110,
              child: pw.Text(
                label,
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColor.fromInt(0xFF666C75),
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                value,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      );
    }

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '[NAMA BENGKEL]',
                    style: const pw.TextStyle(
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Nota servis',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColor.fromInt(0xFF666C75),
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    service.queueCode,
                    style: const pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    service.status.label,
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Divider(color: const PdfColor.fromInt(0xFFE6E7EB)),
          pw.SizedBox(height: 12),
          line('Pelanggan', service.customerName),
          line('Nomor HP', service.phone),
          line('Perangkat', '${service.deviceType.label} - ${service.brand}'),
          line('Keluhan', service.complaint),
          if (service.note != null && service.note!.trim().isNotEmpty)
            line('Catatan', service.note!),
          pw.SizedBox(height: 8),
          pw.Divider(color: const PdfColor.fromInt(0xFFE6E7EB)),
          pw.SizedBox(height: 12),
          line('Tanggal masuk', formatTanggal(service.dateIn)),
          line(
            'Tanggal selesai',
            service.dateDone == null ? '-' : formatTanggal(service.dateDone!),
          ),
          line(
            'Tanggal diambil',
            service.dateTaken == null ? '-' : formatTanggal(service.dateTaken!),
          ),
          line('Status akhir', service.status.label),
          pw.SizedBox(height: 8),
          pw.Divider(color: const PdfColor.fromInt(0xFFE6E7EB)),
          pw.SizedBox(height: 12),
          line(
            'Estimasi biaya',
            service.estimatedCost == null
                ? 'Belum diestimasi'
                : formatRupiah(service.estimatedCost!),
          ),
          line(
            'Biaya final',
            service.finalCost == null
                ? 'Belum ada'
                : formatRupiah(service.finalCost!),
          ),
          pw.SizedBox(height: 24),
          pw.Divider(color: const PdfColor.fromInt(0xFFE6E7EB)),
          pw.SizedBox(height: 8),
          pw.Text(
            'Dokumen dibuat oleh Brave Service. Identitas bengkel belum diisi.',
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColor.fromInt(0xFF666C75),
            ),
          ),
        ],
      ),
    );

    return document.save();
  }

  static Future<void> share(Service service) async {
    final bytes = await buildPdf(service);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'nota-${service.queueCode}.pdf',
    );
  }
}
