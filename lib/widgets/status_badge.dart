import 'package:flutter/material.dart';

import '../core/status_meta.dart';
import '../models/enums.dart';

/// Badge teks status servis dengan warna kontras WCAG dari [styleForStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final ServiceStatus status;

  @override
  Widget build(BuildContext context) {
    final style = styleForStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: style.foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
