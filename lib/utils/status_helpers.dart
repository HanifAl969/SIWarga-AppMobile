import 'package:flutter/material.dart';

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'menunggu':
      return Colors.red;
    case 'diproses':
      return Colors.orange;
    case 'selesai':
      return Colors.green;
    case 'ditolak':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

IconData statusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'menunggu':
      return Icons.hourglass_empty;
    case 'diproses':
      return Icons.engineering;
    case 'selesai':
      return Icons.check_circle;
    case 'ditolak':
      return Icons.cancel;
    default:
      return Icons.help_outline;
  }
}
