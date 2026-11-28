import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/enums.dart';
import '../models/service.dart';
import 'overdue_badge.dart';
import 'status_badge.dart';
import 'tinted_image.dart';

/// Kartu servis berfoto untuk carousel di Beranda.
class FeaturedServiceCard extends StatelessWidget {
  const FeaturedServiceCard({
    required this.service,
    this.now,
    this.onTap,
    super.key,
  });

  final Service service;
  final DateTime? now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final asset = service.deviceType == DeviceType.laptop
        ? 'assets/images/device-laptop.jpg'
        : 'assets/images/device-phone.jpg';
    final reference = now ?? DateTime.now();

    return SizedBox(
      width: 208,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: cardShadows,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 128,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        TintedImage(asset: asset),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: StatusBadge(status: service.status),
                        ),
                        Positioned(
                          top: 42,
                          left: 10,
                          child: OverdueBadge(
                            service: service,
                            now: reference,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.queueCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service.customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${service.brand} · ${service.deviceType.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Masuk ${formatTanggal(service.dateIn)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
