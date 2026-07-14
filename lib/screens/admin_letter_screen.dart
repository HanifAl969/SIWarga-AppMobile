import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/letter_provider.dart';
import 'letter_detail_screen.dart';
import '../widgets/empty_state.dart';

class AdminLetterScreen extends StatelessWidget {
  const AdminLetterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final letterProv = context.watch<LetterProvider>();

    final letters = letterProv.letters;

    Color statusColor(String s) {
      switch (s) {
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

    IconData statusIcon(String s) {
      switch (s) {
        case 'diproses':
          return Icons.engineering;
        case 'selesai':
          return Icons.check_circle;
        case 'ditolak':
          return Icons.cancel;
        default:
          return Icons.hourglass_empty;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Surat')),
      body: letters.isEmpty
          ? const EmptyState(
              icon: Icons.description,
              title: 'Belum ada pengajuan surat',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: letters.length,
              itemBuilder: (context, index) {
                final l = letters[index];
                final sc = statusColor(l.status);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: sc.withValues(alpha: 0.2),
                      child: Icon(statusIcon(l.status), color: sc),
                    ),
                    title: Text(l.letterType,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(
                      '${l.userName} • ${l.date} • ${l.status}',
                      style: TextStyle(color: sc),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LetterDetailScreen(letter: l),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
