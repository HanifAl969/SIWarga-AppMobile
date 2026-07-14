import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/letter_model.dart';
import '../providers/auth_provider.dart';
import '../providers/letter_provider.dart';

class AddLetterScreen extends StatefulWidget {
  const AddLetterScreen({super.key});

  @override
  State<AddLetterScreen> createState() => _AddLetterScreenState();
}

class _AddLetterScreenState extends State<AddLetterScreen> {
  final _reasonC = TextEditingController();
  String? _selectedType;
  bool _loading = false;

  @override
  void dispose() {
    _reasonC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedType == null || _reasonC.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      final auth = context.read<AuthProvider>();
      final letter = LetterModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: auth.userId,
        userName: auth.userName,
        letterType: _selectedType!,
        reason: _reasonC.text.trim(),
        date:
            '${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year}',
      );
      await context.read<LetterProvider>().submitLetter(letter);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengajuan surat berhasil dikirim'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _monthName(int m) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Surat')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Jenis Surat',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...letterTypes.map((type) => RadioListTile<String>(
                  title: Text(type, style: const TextStyle(fontSize: 14)),
                  value: type,
                  groupValue: _selectedType,
                  onChanged: (v) => setState(() => _selectedType = v),
                  dense: true,
                  toggleable: true,
                )),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonC,
              decoration: const InputDecoration(
                labelText: 'Alasan Pengajuan',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _loading ? null : _submit,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send),
                label: Text(_loading ? 'Mengirim...' : 'Ajukan Surat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
