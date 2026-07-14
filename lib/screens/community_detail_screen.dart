import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/community_thread_model.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../providers/user_provider.dart';
import 'add_thread_screen.dart';
import 'thread_detail_screen.dart';

class CommunityDetailScreen extends StatefulWidget {
  final String communityId;

  const CommunityDetailScreen({super.key, required this.communityId});

  @override
  State<CommunityDetailScreen> createState() => _CommunityDetailScreenState();
}

class _CommunityDetailScreenState extends State<CommunityDetailScreen> {
  List<CommunityThreadModel> _threads = [];
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prov = context.read<CommunityProvider>();
    final threads = await prov.getThreads(widget.communityId);
    final members = await prov.getMembers(widget.communityId);
    if (mounted) {
      setState(() {
        _threads = threads;
        _members = members;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final communityProv = context.watch<CommunityProvider>();
    final auth = context.watch<AuthProvider>();
    final userProv = context.watch<UserProvider>();
    final theme = Theme.of(context);

    final community = communityProv.communities
        .where((c) => c.id == widget.communityId)
        .firstOrNull;

    if (community == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Komunitas')),
        body: const Center(child: Text('Komunitas tidak ditemukan')),
      );
    }

    final isKetua = community.ketuaId == auth.userId;
    final canManage = auth.isAdmin || isKetua;

    final isMember = _members.any((m) => m['userId'] == auth.userId);

    return Scaffold(
      appBar: AppBar(
        title: Text(community.name),
        actions: [
          if (canManage)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditDialog(context, community);
                } else if (value == 'delete') {
                  _confirmDelete(context, community.id);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('Edit Komunitas'),
                  ),
                ),
                if (auth.isAdmin)
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: Colors.red),
                      title: Text('Hapus Komunitas',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          if (community.photoPath != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(community.photoPath!),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          if (community.photoPath != null)
                            const SizedBox(height: 12),
                          Text(community.name,
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          if (community.description.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                community.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          if (community.schedule != null &&
                              community.schedule!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today,
                                      size: 16,
                                      color: theme.colorScheme.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Jadwal: ${community.schedule}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                              color: theme
                                                  .colorScheme.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const Divider(),
                          Row(
                            children: [
                              Text('Ketua: ',
                                  style: theme.textTheme.labelSmall),
                              Text(
                                userProv.getUserName(community.ketuaId) ??
                                    'Tidak diketahui',
                                style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text('${_members.length} anggota',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme
                                          .colorScheme.onSurfaceVariant)),
                              const Spacer(),
                              if (!isKetua)
                                TextButton(
                                  onPressed: () {
                                    if (isMember) {
                                      communityProv.leaveCommunity(
                                          community.id, auth.userId);
                                    } else {
                                      communityProv.joinCommunity(
                                          community.id, auth.userId);
                                    }
                                  },
                                  child: Text(
                                      isMember ? 'Keluar' : 'Gabung'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Utas',
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold)),
                      if (isMember)
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddThreadScreen(
                                    communityId: community.id),
                              ),
                            );
                            _loadData();
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Buat Utas'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_threads.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          isMember
                              ? 'Belum ada utas. Buat utas pertama!'
                              : 'Belum ada utas',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ..._threads.map(
                      (t) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Text(
                              t.title[0].toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          title: Text(t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            '${userProv.getUserName(t.userId) ?? 'Unknown'} • ${t.commentCount} komentar',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ThreadDetailScreen(
                                    thread: t, communityId: community.id),
                              ),
                            );
                            _loadData();
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  void _showEditDialog(BuildContext context, dynamic community) {
    final nameC = TextEditingController(text: community.name);
    final descC = TextEditingController(text: community.description);
    String scheduleDate = '';
    String scheduleTime = '';

    if (community.schedule != null && community.schedule!.contains(' ')) {
      final parts = community.schedule!.split(' ');
      scheduleDate = parts[0];
      if (parts.length > 1) scheduleTime = parts[1];
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Komunitas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama Komunitas',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descC,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now()
                              .add(const Duration(days: 365 * 2)),
                          locale: const Locale('id'),
                        );
                        if (picked != null) {
                          setDialogState(() => scheduleDate =
                              '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(scheduleDate.isEmpty
                          ? 'Tanggal'
                          : scheduleDate),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setDialogState(() => scheduleTime =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
                        }
                      },
                      icon: const Icon(Icons.access_time, size: 18),
                      label: Text(scheduleTime.isEmpty
                          ? 'Jam'
                          : scheduleTime),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final schedule = scheduleDate.isNotEmpty
                    ? '$scheduleDate ${scheduleTime.isNotEmpty ? scheduleTime : ''}'
                    : null;
                await context.read<CommunityProvider>().updateCommunity(
                      community.id,
                      name: nameC.text.trim(),
                      description: descC.text.trim(),
                      schedule: schedule,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String communityId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Komunitas'),
        content:
            const Text('Yakin ingin menghapus komunitas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red),
            onPressed: () {
              context
                  .read<CommunityProvider>()
                  .deleteCommunity(communityId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
