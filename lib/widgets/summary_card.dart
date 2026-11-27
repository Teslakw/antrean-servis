import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Kartu ringkasan satu metrik dengan angka besar dan label.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.label,
    required this.value,
    this.icon,
    this.highlighted = false,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final bgColor = highlighted ? ink : surface;
    final valueColor = highlighted ? Colors.white : ink;
    final labelColor =
        highlighted ? Colors.white.withValues(alpha: 0.78) : muted;
    final iconBg =
        highlighted ? Colors.white.withValues(alpha: 0.14) : accentSoft;
    final iconColor = highlighted ? Colors.white : primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted ? Colors.white.withValues(alpha: 0.12) : outline,
        ),
        boxShadow: cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: labelColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
