import 'package:flutter/material.dart';

/// Foto lokal dengan duotone redup dan tint merah tipis agar menyatu dengan tema.
class TintedImage extends StatelessWidget {
  const TintedImage({
    required this.asset,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    super.key,
  });

  final String asset;
  final BoxFit fit;
  final Alignment alignment;

  static const ColorFilter _grayscale = ColorFilter.matrix(<double>[
    0.299, 0.587, 0.114, 0, 0,
    0.299, 0.587, 0.114, 0, 0,
    0.299, 0.587, 0.114, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: _grayscale,
          child: Image.asset(
            asset,
            fit: fit,
            alignment: alignment,
            filterQuality: FilterQuality.medium,
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x00111318),
                Color(0x14111318),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
