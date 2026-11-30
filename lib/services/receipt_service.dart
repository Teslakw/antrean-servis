import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/formatters.dart';
import '../models/service.dart';

/// Nota servis satu halaman. Identitas bengkel masih placeholder.
class ReceiptService {
  ReceiptService._();

  static const _ink = PdfColor.fromInt(0xFF111318);
  static const _muted = PdfColor.fromInt(0xFF666C75);
  static const _line = PdfColor.fromInt(0xFFE6E7EB);
  static const _soft = PdfColor.fromInt(0xFFF4F5F7);

  static Future<Uint8List> buildPdf(Service service) async {
    final document = pw.Document();

    pw.Widget rule() {
      return pw.Container(height: 0.7, color: _line);
    }

    pw.Widget sectionLabel(String value) {
      return pw.Text(
        value.toUpperCase(),
        style: const pw.TextStyle(
          color: _muted,
          fontSize: 7.5,
          fontWeight: pw.FontWeight.bold,
          letterSpacing: 1.2,
        ),
      );
    }

    pw.Widget dateCell(String label, String value) {
      return pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            sectionLabel(label),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    pw.Widget verticalRule() {
      return pw.Container(
        width: 0.7,
        height: 26,
        margin: const pw.EdgeInsets.symmetric(horizontal: 12),
        color: _line,
      );
    }

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(38, 38, 38, 28),
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 9),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: _line, width: 0.7),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Dokumen dibuat oleh Brave Service.',
                style: const pw.TextStyle(color: _muted, fontSize: 7.5),
              ),
              pw.Text(
                'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                style: const pw.TextStyle(color: _muted, fontSize: 7.5),
              ),
            ],
          ),
        ),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Nota servis'),
                    pw.SizedBox(height: 7),
                    pw.Text(
                      '[NAMA BENGKEL]',
                      style: const pw.TextStyle(
                        color: _ink,
                        fontSize: 21,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: -0.4,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Bukti servis perangkat',
                      style: const pw.TextStyle(
                        color: _muted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    service.queueCode,
                    style: const pw.TextStyle(
                      color: _ink,
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: -0.7,
                    ),
                  ),
                  pw.SizedBox(height: 7),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _soft,
                      border: pw.Border.all(color: _line, width: 0.6),
                      borderRadius: pw.BorderRadius.circular(10),
                    ),
                    child: pw.Text(
                      service.status.label.toUpperCase(),
                      style: const pw.TextStyle(
                        color: _ink,
                        fontSize: 7.5,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          rule(),
          pw.SizedBox(height: 16),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Pelanggan'),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      service.customerName,
                      style: const pw.TextStyle(
                        color: _ink,
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      service.phone,
                      style: const pw.TextStyle(
                        color: _muted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 28),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Perangkat'),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      '${service.deviceType.label} - ${service.brand}',
                      style: const pw.TextStyle(
                        color: _ink,
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Masuk ${formatTanggal(service.dateIn)}',
                      style: const pw.TextStyle(
                        color: _muted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: pw.BoxDecoration(
              color: _soft,
              borderRadius: pw.BorderRadius.circular(9),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                dateCell('Diterima', formatTanggal(service.dateIn)),
                verticalRule(),
                dateCell(
                  'Selesai',
                  service.dateDone == null
                      ? '-'
                      : formatTanggal(service.dateDone!),
                ),
                verticalRule(),
                dateCell(
                  'Diambil',
                  service.dateTaken == null
                      ? '-'
                      : formatTanggal(service.dateTaken!),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          sectionLabel('Keluhan'),
          pw.SizedBox(height: 6),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: _soft,
              borderRadius: pw.BorderRadius.circular(9),
            ),
            child: pw.Text(
              service.complaint,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 10.5,
                height: 1.5,
              ),
            ),
          ),
          if (service.note != null && service.note!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 14),
            sectionLabel('Catatan'),
            pw.SizedBox(height: 5),
            pw.Text(
              service.note!,
              style: const pw.TextStyle(
                color: _muted,
                fontSize: 9.5,
                height: 1.45,
              ),
            ),
          ],
          pw.SizedBox(height: 18),
          sectionLabel('Biaya'),
          pw.SizedBox(height: 7),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Estimasi'),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      service.estimatedCost == null
                          ? 'Belum diestimasi'
                          : formatRupiah(service.estimatedCost!),
                      style: const pw.TextStyle(
                        color: _ink,
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Container(
                width: 190,
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                decoration: pw.BoxDecoration(
                  color: service.finalCost == null ? _soft : _ink,
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'BIAYA FINAL',
                      style: pw.TextStyle(
                        color: service.finalCost == null ? _muted : _soft,
                        fontSize: 7.5,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      service.finalCost == null
                          ? 'Belum ada'
                          : formatRupiah(service.finalCost!),
                      style: pw.TextStyle(
                        color: service.finalCost == null ? _ink : PdfColors.white,
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          rule(),
          pw.SizedBox(height: 8),
          pw.Text(
            'Identitas bengkel belum diisi. Nama, alamat, dan kontak bengkel '
            'akan ditambahkan setelah ditentukan.',
            style: const pw.TextStyle(
              color: _muted,
              fontSize: 8,
              height: 1.4,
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
