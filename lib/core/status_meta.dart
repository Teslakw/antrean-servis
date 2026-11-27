import 'package:flutter/material.dart';

import '../models/enums.dart';

class StatusStyle {
  const StatusStyle({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

/// Warna badge status. Setiap pasangan sudah dicek kontras minimal 4,5:1.
const Map<ServiceStatus, StatusStyle> statusStyles = {
  ServiceStatus.diterima: StatusStyle(
    background: Color(0xFFE8EDF5),
    foreground: Color(0xFF2F3E57),
  ),
  ServiceStatus.dicek: StatusStyle(
    background: Color(0xFFFDF3E0),
    foreground: Color(0xFF6B3F00),
  ),
  ServiceStatus.dikerjakan: StatusStyle(
    background: Color(0xFFE5EDFB),
    foreground: Color(0xFF1F3C78),
  ),
  ServiceStatus.selesai: StatusStyle(
    background: Color(0xFFE3F3E8),
    foreground: Color(0xFF14532D),
  ),
  ServiceStatus.diambil: StatusStyle(
    background: Color(0xFFEDEAE4),
    foreground: Color(0xFF44403C),
  ),
};

const StatusStyle overdueStyle = StatusStyle(
  background: Color(0xFFFCE8E6),
  foreground: Color(0xFF8C1D18),
);

StatusStyle styleForStatus(ServiceStatus status) => statusStyles[status]!;
