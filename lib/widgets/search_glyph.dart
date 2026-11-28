import 'package:flutter/material.dart';

/// Ikon cari bergaris tipis, digambar sendiri agar lebih ringan dari ikon bawaan.
class SearchGlyph extends StatelessWidget {
  const SearchGlyph({
    required this.size,
    required this.color,
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SearchGlyphPainter(color: color),
    );
  }
}

class _SearchGlyphPainter extends CustomPainter {
  const _SearchGlyphPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round;
    final center = Offset(size.width * 0.43, size.height * 0.43);
    canvas.drawCircle(center, size.width * 0.27, stroke);
    canvas.drawLine(
      Offset(size.width * 0.63, size.height * 0.63),
      Offset(size.width * 0.83, size.height * 0.83),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_SearchGlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}
