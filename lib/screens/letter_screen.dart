import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/letter_provider.dart';
import 'add_letter_screen.dart';
import 'letter_detail_screen.dart';
import '../widgets/empty_state.dart';

class LetterScreen extends StatefulWidget {
  const LetterScreen({super.key});

  @override
  State<LetterScreen> createState() => _LetterScreenState();
}

class _LetterScreenState extends State<LetterScreen> {
  List<dynamic> _userLetters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = context.read<AuthProvider>().userId;
    final letters = await context.read<LetterProvider>().getLettersByUser(userId);
    if (mounted) {
      setState(() {
        _userLetters = letters;
        _loading = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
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

  IconData _statusIcon(String status) {
    switch (status) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Surat')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _userLetters.isEmpty
              ? const EmptyState(
                  icon: Icons.description,
                  title: 'Belum ada pengajuan surat',
                  subtitle: 'Tekan + untuk mengajukan',
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _userLetters.length,
                    itemBuilder: (context, index) {
                      final l = _userLetters[index];
                      final sc = _statusColor(l.status);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: sc.withValues(alpha: 0.2),
                            child: Icon(_statusIcon(l.status), color: sc),
                          ),
                          title: Text(l.letterType,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: Text(
                            '${l.date} • ${l.status}',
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
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddLetterScreen()),
          );
          if (mounted) _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
