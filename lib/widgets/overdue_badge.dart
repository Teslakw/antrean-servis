import 'package:flutter/material.dart';

import '../core/status_meta.dart';
import '../models/service.dart';

/// Penanda lewat waktu dengan ikon jam dan teks jumlah hari.
/// Hanya tampil apabila [Service.isOverdue] bernilai benar.
class OverdueBadge extends StatelessWidget {
  const OverdueBadge({
    required this.service,
    this.now,
    super.key,
  });

  final Service service;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final reference = now ?? DateTime.now();
    if (!service.isOverdue(reference)) {
      return const SizedBox.shrink();
    }

    final days = service.daysSinceDateIn(reference);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: overdueStyle.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule,
            size: 14,
            color: overdueStyle.foreground,
          ),
          const SizedBox(width: 4),
          Text(
            'Lewat $days hari',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: overdueStyle.foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
