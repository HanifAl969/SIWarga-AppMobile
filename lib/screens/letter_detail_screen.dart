import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../models/letter_model.dart';
import '../providers/auth_provider.dart';
import '../providers/letter_provider.dart';

class LetterDetailScreen extends StatefulWidget {
  final LetterModel letter;

  const LetterDetailScreen({super.key, required this.letter});

  @override
  State<LetterDetailScreen> createState() => _LetterDetailScreenState();
}

class _LetterDetailScreenState extends State<LetterDetailScreen> {
  final _noteC = TextEditingController();

  @override
  void dispose() {
    _noteC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final letterProv = context.watch<LetterProvider>();
    final letter = letterProv.letters.where((l) => l.id == widget.letter.id).firstOrNull ?? widget.letter;

    Color statusColor;
    switch (letter.status) {
      case 'menunggu':
        statusColor = Colors.red;
        break;
      case 'diproses':
        statusColor = Colors.orange;
        break;
      case 'selesai':
        statusColor = Colors.green;
        break;
      case 'ditolak':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    IconData statusIcon;
    switch (letter.status) {
      case 'diproses':
        statusIcon = Icons.engineering;
        break;
      case 'selesai':
        statusIcon = Icons.check_circle;
        break;
      case 'ditolak':
        statusIcon = Icons.cancel;
        break;
      default:
        statusIcon = Icons.hourglass_empty;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengajuan Surat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          letter.letterType,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(
                        label: Text(
                          letter.status,
                          style: TextStyle(color: statusColor, fontSize: 12),
                        ),
                        backgroundColor: statusColor.withValues(alpha: 0.1),
                        avatar: Icon(statusIcon, color: statusColor, size: 16),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const Divider(),
                  _detailRow('Pemohon', letter.userName),
                  _detailRow('Tanggal', letter.date),
                  _detailRow('Alasan', letter.reason),
                  if (letter.adminNote != null && letter.adminNote!.isNotEmpty)
                    _detailRow('Catatan Admin', letter.adminNote!),
                  if (letter.filePath != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final file = File(letter.filePath!);
                          if (await file.exists()) {
                            await Printing.sharePdf(
                              bytes: await file.readAsBytes(),
                              filename: '${letter.letterType}.pdf',
                            );
                          }
                        },
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Lihat File Surat'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (auth.isAdmin && letter.status == 'menunggu') ...[
            const SizedBox(height: 16),
            TextField(
              controller: _noteC,
              decoration: const InputDecoration(
                labelText: 'Catatan Admin (opsional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _updateStatus(letter, 'ditolak');
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      _updateStatus(letter, 'diproses');
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Proses'),
                  ),
                ),
              ],
            ),
          ],
          if (auth.isAdmin && letter.status == 'diproses') ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  _updateStatus(letter, 'selesai');
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Selesaikan & Generate PDF'),
                style: FilledButton.styleFrom(backgroundColor: Colors.green),
              ),
            ),
          ],
          if (auth.isAdmin && letter.status != 'selesai') ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => _delete(letter),
                icon: const Icon(Icons.delete),
                label: const Text('Hapus Pengajuan'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          Expanded(child: Text(':  $value', style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Future<void> _updateStatus(LetterModel letter, String status) async {
    await context.read<LetterProvider>().updateStatus(
          letter.id,
          status,
          adminNote: _noteC.text.trim().isNotEmpty ? _noteC.text.trim() : null,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status diubah menjadi $status'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _delete(LetterModel letter) async {
    await context.read<LetterProvider>().deleteLetter(letter.id);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengajuan dihapus'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
