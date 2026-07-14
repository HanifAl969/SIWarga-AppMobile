import 'package:flutter/material.dart';
import '../utils/status_helpers.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final IconData? icon;
  final bool pill;

  const StatusBadge({
    super.key,
    required this.status,
    this.icon,
    this.pill = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    final iconData = icon ?? statusIcon(status);

    if (pill) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconData, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              status,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: color),
    );
  }
}
