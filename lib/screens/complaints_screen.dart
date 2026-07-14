import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/complaint_provider.dart';
import 'add_complaint_screen.dart';
import 'complaint_detail_screen.dart';
import '../widgets/empty_state.dart';

class ComplaintsScreen extends StatelessWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final complaints = context.watch<ComplaintProvider>();

    final displayList = complaints.complaints;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pengaduan')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: displayList.isEmpty
            ? const EmptyState(
                key: ValueKey('empty'),
                icon: Icons.report_gmailerrorred,
                title: 'Belum ada laporan',
                subtitle: 'Tekan + untuk melapor',
              )
            : ListView.builder(
                key: const ValueKey('list'),
              padding: const EdgeInsets.all(12),
              itemCount: displayList.length,
              itemBuilder: (context, index) {
                final c = displayList[index];
                Color statusColor;
                switch (c.status) {
                  case 'Diproses':
                    statusColor = Colors.orange;
                    break;
                  case 'Selesai':
                    statusColor = Colors.green;
                    break;
                  default:
                    statusColor = Colors.red;
                }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                        c.status == 'Menunggu'
                            ? Icons.hourglass_empty
                            : c.status == 'Diproses'
                                ? Icons.engineering
                                : Icons.check_circle,
                        color: statusColor,
                      ),
                    ),
                    title: Text(c.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${c.date} • ${c.status}',
                      style: TextStyle(color: statusColor),
                    ),
                    trailing: c.imagePath != null
                        ? const Icon(Icons.image, size: 20)
                        : null,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ComplaintDetailScreen(complaint: c),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
        ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddComplaintScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
