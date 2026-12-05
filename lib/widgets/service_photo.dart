import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/service.dart';
import '../services/photo_storage.dart';
import 'tinted_image.dart';

/// Foto servis: memakai file kondisi asli bila ada, lalu jatuh ke aset perangkat.
class ServicePhoto extends StatelessWidget {
  const ServicePhoto({
    required this.service,
    this.fallbackAsset,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    super.key,
  });

  final Service service;
  final String? fallbackAsset;
  final BoxFit fit;
  final Alignment alignment;

  static String fallbackFor(DeviceType type) => type == DeviceType.laptop
      ? 'assets/images/device-laptop.jpg'
      : 'assets/images/device-phone.jpg';

  @override
  Widget build(BuildContext context) {
    return TintedImage(
      asset: fallbackAsset ?? fallbackFor(service.deviceType),
      file: PhotoStorage.existingFile(service.photoPath),
      fit: fit,
      alignment: alignment,
    );
  }
}
