import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/formatters.dart';
import '../models/service.dart';

/// Nota servis dalam format slip thermal 80 mm, bukan halaman A4.
class ReceiptService {
  ReceiptService._();

  static const _ink = PdfColor.fromInt(0xFF111318);
  static const _muted = PdfColor.fromInt(0xFF5F646C);
  static const _line = PdfColor.fromInt(0xFFB9BCC2);

  static Future<Uint8List> buildPdf(Service service) async {
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.courier(),
        bold: pw.Font.courierBold(),
      ),
    );

    pw.Widget dashedRule() {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 8),
        child: pw.Row(
          children: List.generate(
            28,
            (index) => pw.Expanded(
              child: pw.Container(
                height: 0.6,
                margin: pw.EdgeInsets.only(right: index == 27 ? 0 : 2),
                color: _line,
              ),
            ),
          ),
        ),
      );
    }

    pw.Widget row(String label, String value, {bool emphasized = false}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 62,
              child: pw.Text(
                label,
                style: const pw.TextStyle(color: _muted, fontSize: 7.5),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                value,
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(
                  color: _ink,
                  fontSize: emphasized ? 9 : 8.5,
                  fontWeight: emphasized
                      ? pw.FontWeight.bold
                      : pw.FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      );
    }

    pw.Widget sectionLabel(String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Text(
          value.toUpperCase(),
          style: const pw.TextStyle(
            color: _muted,
            fontSize: 7,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
      );
    }

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              '[NAMA BENGKEL]',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'NOTA SERVIS',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Brave Service',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(color: _muted, fontSize: 7),
            ),
            dashedRule(),
            row('No.', service.queueCode, emphasized: true),
            row('Masuk', formatTanggal(service.dateIn)),
            row('Status', service.status.label),
            dashedRule(),
            row('Pelanggan', service.customerName),
            row('HP', service.phone),
            row(
              'Perangkat',
              '${service.deviceType.label} - ${service.brand}',
            ),
            dashedRule(),
            sectionLabel('Keluhan'),
            pw.Text(
              service.complaint,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 8.5,
                height: 1.35,
              ),
            ),
            if (service.note != null && service.note!.trim().isNotEmpty) ...[
              pw.SizedBox(height: 6),
              sectionLabel('Catatan'),
              pw.Text(
                service.note!,
                style: const pw.TextStyle(
                  color: _muted,
                  fontSize: 8,
                  height: 1.3,
                ),
              ),
            ],
            dashedRule(),
            row('Diterima', formatTanggal(service.dateIn)),
            row(
              'Selesai',
              service.dateDone == null
                  ? '-'
                  : formatTanggal(service.dateDone!),
            ),
            row(
              'Diambil',
              service.dateTaken == null
                  ? '-'
                  : formatTanggal(service.dateTaken!),
            ),
            dashedRule(),
            row(
              'Estimasi',
              service.estimatedCost == null
                  ? 'Belum diestimasi'
                  : formatRupiah(service.estimatedCost!),
            ),
            row(
              'Biaya final',
              service.finalCost == null
                  ? 'Belum ada'
                  : formatRupiah(service.finalCost!),
              emphasized: true,
            ),
            pw.SizedBox(height: 4),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 6),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  top: pw.BorderSide(color: _line, width: 0.6),
                  bottom: pw.BorderSide(color: _line, width: 0.6),
                ),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      'TOTAL',
                      style: const pw.TextStyle(
                        color: _ink,
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Text(
                    service.finalCost == null
                        ? 'Belum ada'
                        : formatRupiah(service.finalCost!),
                    style: const pw.TextStyle(
                      color: _ink,
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            dashedRule(),
            pw.Text(
              'Terima kasih',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Simpan nota ini sebagai bukti servis.',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(color: _muted, fontSize: 7),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'Dokumen dibuat oleh Brave Service. Identitas bengkel '
              'belum diisi.',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(color: _muted, fontSize: 6.5, height: 1.3),
            ),
          ],
        ),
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
