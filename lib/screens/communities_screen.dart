import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../providers/user_provider.dart';
import 'community_detail_screen.dart';
import '../widgets/empty_state.dart';

class CommunitiesScreen extends StatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  State<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends State<CommunitiesScreen> {
  @override
  Widget build(BuildContext context) {
    final communityProv = context.watch<CommunityProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Komunitas'),
      ),
      body: communityProv.communities.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const EmptyState(
                    icon: Icons.groups,
                    title: 'Belum ada komunitas',
                  ),
                  if (auth.isAdmin)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: FilledButton.icon(
                        onPressed: () => _showCreateDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Buat Komunitas'),
                      ),
                    ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (auth.isAdmin)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FilledButton.icon(
                      onPressed: () => _showCreateDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Buat Komunitas Baru'),
                    ),
                  ),
                ...communityProv.communities.map(
                  (c) => _CommunityCard(
                    community: c,
                    auth: auth,
                    communityProv: communityProv,
                    theme: theme,
                  ),
                ),
              ],
            ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final nameC = TextEditingController();
    final descC = TextEditingController();
    String? photoPath;
    String? selectedKetuaId;
    String scheduleDate = '';
    String scheduleTime = '';
    final userProv = context.read<UserProvider>();
    final approvedUsers = userProv.users
        .where((u) => u.status.value == 'approved')
        .toList();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Buat Komunitas Baru'),
          content: SingleChildScrollView(
            child: Column(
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
                            firstDate: DateTime.now(),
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
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final file = await picker.pickImage(
                        source: ImageSource.gallery);
                    if (file != null) {
                      setDialogState(() => photoPath = file.path);
                    }
                  },
                  icon: const Icon(Icons.photo),
                  label: Text(photoPath != null
                      ? 'Foto dipilih'
                      : 'Pilih Foto Komunitas'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField(
                  initialValue: selectedKetuaId,
                  items: approvedUsers
                      .map((u) => DropdownMenuItem(
                          value: u.id,
                          child:
                              Text('${u.name} (Blok ${u.blok})')))
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => selectedKetuaId = v),
                  decoration: const InputDecoration(
                    labelText: 'Ketua Komunitas',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameC.text.trim().isEmpty ||
                    selectedKetuaId == null) {
                  return;
                }
                final schedule = scheduleDate.isNotEmpty
                    ? '$scheduleDate ${scheduleTime.isNotEmpty ? scheduleTime : ''}'
                    : null;
                await context
                    .read<CommunityProvider>()
                    .createCommunity(
                      nameC.text.trim(),
                      descC.text.trim(),
                      photoPath,
                      schedule,
                      selectedKetuaId!,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Buat'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityCard extends StatelessWidget {
  final dynamic community;
  final AuthProvider auth;
  final CommunityProvider communityProv;
  final ThemeData theme;

  const _CommunityCard({
    required this.community,
    required this.auth,
    required this.communityProv,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CommunityDetailScreen(communityId: community.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                backgroundImage: community.photoPath != null
                    ? FileImage(File(community.photoPath!))
                    : null,
                child: community.photoPath == null
                    ? Icon(Icons.groups,
                        color: theme.colorScheme.onPrimaryContainer)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(community.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    if (community.description.isNotEmpty)
                      Text(community.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.people,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          '${community.memberCount} anggota',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              FutureBuilder<bool>(
                future: communityProv.isMember(
                    community.id, auth.userId),
                initialData: false,
                builder: (context, snapshot) {
                  final isMember = snapshot.data ?? false;
                  return TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: isMember
                          ? Colors.red
                          : theme.colorScheme.primary,
                    ),
                    onPressed: () {
                      if (isMember) {
                        communityProv.leaveCommunity(
                            community.id, auth.userId);
                      } else {
                        communityProv.joinCommunity(
                            community.id, auth.userId);
                      }
                    },
                    child: Text(isMember ? 'Keluar' : 'Gabung'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
