import 'package:flutter/material.dart';

/// Ikon rumah membulat bergaya minimalis (isi dengan potongan pintu saat aktif).
class HomeGlyph extends StatelessWidget {
  const HomeGlyph({
    required this.filled,
    required this.color,
    this.size = 22,
    super.key,
  });

  final bool filled;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _HomeGlyphPainter(filled: filled, color: color),
    );
  }
}

class _HomeGlyphPainter extends CustomPainter {
  const _HomeGlyphPainter({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final house = Path()
      ..moveTo(s * 0.50, s * 0.12)
      ..lineTo(s * 0.14, s * 0.42)
      ..quadraticBezierTo(s * 0.10, s * 0.45, s * 0.10, s * 0.51)
      ..lineTo(s * 0.10, s * 0.80)
      ..quadraticBezierTo(s * 0.10, s * 0.88, s * 0.18, s * 0.88)
      ..lineTo(s * 0.82, s * 0.88)
      ..quadraticBezierTo(s * 0.90, s * 0.88, s * 0.90, s * 0.80)
      ..lineTo(s * 0.90, s * 0.51)
      ..quadraticBezierTo(s * 0.90, s * 0.45, s * 0.86, s * 0.42)
      ..close();

    if (filled) {
      final door = RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.42, s * 0.56, s * 0.16, s * 0.24),
        Radius.circular(s * 0.08),
      );
      final combined = Path.combine(
        PathOperation.difference,
        house,
        Path()..addRRect(door),
      );
      canvas.drawPath(
        combined,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawPath(
        house,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.75
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_HomeGlyphPainter old) =>
      old.filled != filled || old.color != color;
}

/// Ikon antrean bergaya garis tipis membulat.
class QueueGlyph extends StatelessWidget {
  const QueueGlyph({
    required this.filled,
    required this.color,
    this.size = 22,
    super.key,
  });

  final bool filled;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _QueueGlyphPainter(filled: filled, color: color),
    );
  }
}

class _QueueGlyphPainter extends CustomPainter {
  const _QueueGlyphPainter({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.14, s * 0.14, s * 0.72, s * 0.72),
      Radius.circular(s * 0.18),
    );
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (filled) {
      final line1 = RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.30, s * 0.34, s * 0.40, s * 0.10),
        Radius.circular(s * 0.05),
      );
      final line2 = RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.30, s * 0.56, s * 0.28, s * 0.10),
        Radius.circular(s * 0.05),
      );
      final cutouts = Path()
        ..addRRect(line1)
        ..addRRect(line2);
      final combined = Path.combine(
        PathOperation.difference,
        Path()..addRRect(box),
        cutouts,
      );
      canvas.drawPath(
        combined,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawRRect(box, stroke);
      canvas.drawLine(
        Offset(s * 0.32, s * 0.39),
        Offset(s * 0.68, s * 0.39),
        stroke,
      );
      canvas.drawLine(
        Offset(s * 0.32, s * 0.59),
        Offset(s * 0.56, s * 0.59),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_QueueGlyphPainter old) =>
      old.filled != filled || old.color != color;
}

/// Ikon tambah servis baru dengan garis tipis membulat.
class AddServiceGlyph extends StatelessWidget {
  const AddServiceGlyph({
    required this.color,
    this.size = 22,
    super.key,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _AddServiceGlyphPainter(color: color),
    );
  }
}

class _AddServiceGlyphPainter extends CustomPainter {
  const _AddServiceGlyphPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.14, s * 0.14, s * 0.72, s * 0.72),
        Radius.circular(s * 0.24),
      ),
      stroke,
    );
    canvas.drawLine(
      Offset(s * 0.50, s * 0.34),
      Offset(s * 0.50, s * 0.66),
      stroke,
    );
    canvas.drawLine(
      Offset(s * 0.34, s * 0.50),
      Offset(s * 0.66, s * 0.50),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_AddServiceGlyphPainter old) => old.color != color;
}
