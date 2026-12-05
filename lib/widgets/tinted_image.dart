import 'dart:io';

import 'package:flutter/material.dart';

/// Foto lokal dengan warna asli yang sedikit diturunkan saturasinya.
class TintedImage extends StatelessWidget {
  const TintedImage({
    required this.asset,
    this.file,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    super.key,
  });

  final String asset;
  final File? file;
  final BoxFit fit;
  final Alignment alignment;

  /// Warna tetap asli; saturasi diturunkan ke 0,9 agar menyatu dengan tema.
  static const ColorFilter _adjust = ColorFilter.matrix(<double>[
    0.9213, 0.0715, 0.0072, 0, 0,
    0.0213, 0.9715, 0.0072, 0, 0,
    0.0213, 0.0715, 0.9072, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: _adjust,
          child: file == null
              ? Image.asset(
                  asset,
                  fit: fit,
                  alignment: alignment,
                  filterQuality: FilterQuality.medium,
                )
              : Image.file(
                  file!,
                  fit: fit,
                  alignment: alignment,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    asset,
                    fit: fit,
                    alignment: alignment,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x00111318),
                Color(0x10111318),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
