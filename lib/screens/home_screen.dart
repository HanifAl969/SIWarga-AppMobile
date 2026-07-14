import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../constants/app_constants.dart';
import '../models/announcement_model.dart';
import '../models/rw_info_model.dart';
import '../providers/auth_provider.dart';
import '../providers/announcement_provider.dart';
import '../providers/rw_info_provider.dart';
import '../providers/user_provider.dart';
import '../providers/agenda_provider.dart';
import '../providers/complaint_provider.dart';
import '../providers/letter_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'announcements_screen.dart';
import 'agenda_screen.dart';
import 'complaints_screen.dart';
import 'admin_letter_screen.dart';
import 'complaint_detail_screen.dart';
import 'letter_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceCtrl;
  late Animation<double> _entranceFade;
  late Animation<Offset> _entranceSlide;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _entranceCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUsers();
    });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final announcements = context.watch<AnnouncementProvider>();
    final rwInfo = context.watch<RwInfoProvider>();
    final userProv = context.watch<UserProvider>();
    final agendaProv = context.watch<AgendaProvider>();
    final complaintProv = context.watch<ComplaintProvider>();
    final letterProv = context.watch<LetterProvider>();
    final theme = Theme.of(context);

    final recentAnnouncements = announcements.announcements.take(3).toList();

    final blocks = ['A', 'B', 'C', 'D'];
    final blockCounts = <String, int>{};
    for (final b in blocks) {
      blockCounts[b] = userProv.users
          .where((u) => u.blok == b && u.status.value == 'approved' && u.role != UserRole.superadmin)
          .length;
    }

    return FadeTransition(
      opacity: _entranceFade,
      child: SlideTransition(
        position: _entranceSlide,
        child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang,',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          auth.userName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            auth.currentUser?.role.label ?? '',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _UpcomingAgenda(agendaProv: agendaProv, theme: theme),
        const SizedBox(height: 16),
        if (auth.isAdmin) ...[
          _AdminNotification(
            complaintProv: complaintProv,
            letterProv: letterProv,
            theme: theme,
          ),
          const SizedBox(height: 16),
        ],
        if (!auth.isAdmin) ...[
          _UserSubmission(
            userId: auth.userId,
            complaintProv: complaintProv,
            letterProv: letterProv,
            theme: theme,
          ),
          const SizedBox(height: 16),
        ],
        _AppDescriptionCard(theme: theme),
        const SizedBox(height: 16),
        _RwInfoCard(
          rwInfo: rwInfo,
          theme: theme,
          canEdit: auth.isSuperadmin,
        ),
        if (auth.isAdmin) ...[
          const SizedBox(height: 16),
          _BlockStatsCard(
            blocks: blocks,
            blockCounts: blockCounts,
            userProv: userProv,
            theme: theme,
          ),
        ],
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pengumuman',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AnnouncementsScreen()),
                );
              },
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (announcements.announcements.isEmpty)
          const EmptyState(
            icon: Icons.notifications_off,
            title: 'Belum ada pengumuman',
          )
        else
          ...recentAnnouncements.map(
            (a) => _AnnouncementCard(announcement: a),
          ),
        if (announcements.announcements.length > 3)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AnnouncementsScreen()),
                );
              },
              child: const Text('Lihat semua pengumuman...'),
            ),
          ),
      ],
    ),
    ),
    );
  }
}

class _AppDescriptionCard extends StatelessWidget {
  final ThemeData theme;

  const _AppDescriptionCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.info,
      title: 'Tentang SiWarga',
      child: Text(
        'SiWarga adalah aplikasi digital untuk warga RT/RW. '
        'Kelola iuran, pantau pengumuman, laporkan masalah, '
        'jelajahi lapak warga, dan berinteraksi dalam komunitas — '
        'semua dalam satu genggaman.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _RwInfoCard extends StatelessWidget {
  final RwInfoProvider rwInfo;
  final ThemeData theme;
  final bool canEdit;

  const _RwInfoCard({
    required this.rwInfo,
    required this.theme,
    required this.canEdit,
  });

  @override
  Widget build(BuildContext context) {
    final info = rwInfo.info;

    return SectionCard(
      icon: Icons.location_city,
      title: 'Info RT/RW',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canEdit)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(Icons.edit,
                    size: 20, color: theme.colorScheme.primary),
                onPressed: () => _showEditDialog(context),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    ClipOval(
                      child: info.ketuaRTPhoto != null
                          ? Image.file(
                              File(info.ketuaRTPhoto!),
                              width: 64, height: 64, fit: BoxFit.cover,
                            )
                          : CircleAvatar(
                              radius: 32,
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Text(
                                info.ketuaRT.isNotEmpty
                                    ? info.ketuaRT[0].toUpperCase()
                                    : '?',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text('Ketua RT',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                    Text(info.ketuaRT,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    ClipOval(
                      child: info.ketuaRWPhoto != null
                          ? Image.file(
                              File(info.ketuaRWPhoto!),
                              width: 64, height: 64, fit: BoxFit.cover,
                            )
                          : CircleAvatar(
                              radius: 32,
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Text(
                                info.ketuaRW.isNotEmpty
                                    ? info.ketuaRW[0].toUpperCase()
                                    : '?',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text('Ketua RW',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                    Text(info.ketuaRW,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _InfoText(label: 'RT', value: info.rt),
          _InfoText(label: 'RW', value: info.rw),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on,
                  size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  info.alamatKantor,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.phone,
                  size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                info.kontak,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.people,
                  size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                '${info.totalWarga} Warga · ${info.totalKK} KK',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final info = rwInfo.info;
    final rtC = TextEditingController(text: info.rt);
    final rwC = TextEditingController(text: info.rw);
    final ketuaRTC = TextEditingController(text: info.ketuaRT);
    final ketuaRWC = TextEditingController(text: info.ketuaRW);
    final totalWargaC =
        TextEditingController(text: info.totalWarga.toString());
    final totalKKC = TextEditingController(text: info.totalKK.toString());
    final alamatC = TextEditingController(text: info.alamatKantor);
    final kontakC = TextEditingController(text: info.kontak);
    final picker = ImagePicker();
    String? ketuaRTPhoto = info.ketuaRTPhoto;
    String? ketuaRWPhoto = info.ketuaRWPhoto;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Info RT/RW'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _photoPicker(
                        label: 'Foto Ketua RT',
                        photoPath: ketuaRTPhoto,
                        onPick: () async {
                          final source = await showDialog<ImageSource>(
                            context: ctx,
                            builder: (c) => AlertDialog(
                              title: const Text('Pilih sumber'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt),
                                    title: const Text('Kamera'),
                                    onTap: () => Navigator.pop(c, ImageSource.camera),
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.photo_library),
                                    title: const Text('Galeri'),
                                    onTap: () => Navigator.pop(c, ImageSource.gallery),
                                  ),
                                ],
                              ),
                            ),
                          );
                          if (source != null) {
                            final picked = await picker.pickImage(
                                source: source, maxWidth: 512);
                            if (picked != null) {
                              ketuaRTPhoto = picked.path;
                              setDialogState(() {});
                            }
                          }
                        },
                        onRemove: () {
                          ketuaRTPhoto = null;
                          setDialogState(() {});
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _photoPicker(
                        label: 'Foto Ketua RW',
                        photoPath: ketuaRWPhoto,
                        onPick: () async {
                          final source = await showDialog<ImageSource>(
                            context: ctx,
                            builder: (c) => AlertDialog(
                              title: const Text('Pilih sumber'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt),
                                    title: const Text('Kamera'),
                                    onTap: () => Navigator.pop(c, ImageSource.camera),
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.photo_library),
                                    title: const Text('Galeri'),
                                    onTap: () => Navigator.pop(c, ImageSource.gallery),
                                  ),
                                ],
                              ),
                            ),
                          );
                          if (source != null) {
                            final picked = await picker.pickImage(
                                source: source, maxWidth: 512);
                            if (picked != null) {
                              ketuaRWPhoto = picked.path;
                              setDialogState(() {});
                            }
                          }
                        },
                        onRemove: () {
                          ketuaRWPhoto = null;
                          setDialogState(() {});
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: rtC,
                  decoration: const InputDecoration(
                      labelText: 'RT', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: rwC,
                  decoration: const InputDecoration(
                      labelText: 'RW', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ketuaRTC,
                  decoration: const InputDecoration(
                      labelText: 'Ketua RT', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ketuaRWC,
                  decoration: const InputDecoration(
                      labelText: 'Ketua RW', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: totalWargaC,
                  decoration: const InputDecoration(
                      labelText: 'Jumlah Warga', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: totalKKC,
                  decoration: const InputDecoration(
                      labelText: 'Jumlah KK', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: alamatC,
                  decoration: const InputDecoration(
                      labelText: 'Alamat Kantor', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: kontakC,
                  decoration: const InputDecoration(
                      labelText: 'Kontak', border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone,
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
              onPressed: () {
                final warga = int.tryParse(totalWargaC.text) ?? 0;
                final kk = int.tryParse(totalKKC.text) ?? 0;
                context.read<RwInfoProvider>().updateInfo(
                      RwInfoModel(
                        rt: rtC.text,
                        rw: rwC.text,
                        ketuaRT: ketuaRTC.text,
                        ketuaRW: ketuaRWC.text,
                        totalWarga: warga,
                        totalKK: kk,
                        alamatKantor: alamatC.text,
                        kontak: kontakC.text,
                        ketuaRTPhoto: ketuaRTPhoto,
                        ketuaRWPhoto: ketuaRWPhoto,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker({
    required String label,
    required String? photoPath,
    required VoidCallback onPick,
    required VoidCallback onRemove,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onPick,
          child: Stack(
            children: [
              ClipOval(
                child: photoPath != null
                    ? Image.file(
                        File(photoPath),
                        width: 64, height: 64, fit: BoxFit.cover,
                      )
                    : CircleAvatar(
                        radius: 32,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(Icons.camera_alt,
                            color: theme.colorScheme.onPrimaryContainer),
                      ),
              ),
              if (photoPath != null)
                Positioned(
                  right: 0, top: 0,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.red, shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(2),
                      child: const Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}

class _InfoText extends StatelessWidget {
  final String label;
  final String value;

  const _InfoText({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text('$label: ',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _UserSubmission extends StatelessWidget {
  final String userId;
  final ComplaintProvider complaintProv;
  final LetterProvider letterProv;
  final ThemeData theme;

  const _UserSubmission({
    required this.userId,
    required this.complaintProv,
    required this.letterProv,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final myComplaints = complaintProv.complaints
        .where((c) => c.userId == userId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final myLetters = letterProv.letters
        .where((l) => l.userId == userId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final combined = <_SubmissionItem>[];
    for (final c in myComplaints.take(3)) {
      combined.add(_SubmissionItem(
        id: c.id,
        title: c.title,
        status: c.status,
        date: c.date,
        type: 'complaint',
        data: c,
      ));
    }
    for (final l in myLetters.take(3)) {
      combined.add(_SubmissionItem(
        id: l.id,
        title: l.letterType,
        status: l.status,
        date: l.date,
        type: 'letter',
        data: l,
      ));
    }
    combined.sort((a, b) => b.date.compareTo(a.date));

    if (combined.isEmpty) return const SizedBox.shrink();

    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengajuan Saya',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            ...combined.take(5).map((item) {
              final statusColor = item.type == 'complaint'
                  ? _complaintStatusColor(item.status)
                  : _letterStatusColor(item.status);
              final icon = item.type == 'complaint'
                  ? Icons.report
                  : Icons.description;
              return ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: statusColor.withValues(alpha: 0.2),
                  child: Icon(icon, size: 16, color: statusColor),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${item.date} • ${item.status}',
                  style: TextStyle(fontSize: 11, color: statusColor),
                ),
                onTap: () {
                  if (item.type == 'complaint') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ComplaintDetailScreen(
                            complaint: item.data),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            LetterDetailScreen(letter: item.data),
                      ),
                    );
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _complaintStatusColor(String s) {
    switch (s) {
      case 'Diproses':
        return Colors.orange;
      case 'Selesai':
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  Color _letterStatusColor(String s) {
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
}

class _SubmissionItem {
  final String id;
  final String title;
  final String status;
  final String date;
  final String type;
  final dynamic data;

  _SubmissionItem({
    required this.id,
    required this.title,
    required this.status,
    required this.date,
    required this.type,
    required this.data,
  });
}

class _AdminNotification extends StatelessWidget {
  final ComplaintProvider complaintProv;
  final LetterProvider letterProv;
  final ThemeData theme;

  const _AdminNotification({
    required this.complaintProv,
    required this.letterProv,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final pendingComplaints = complaintProv.complaints
        .where((c) => c.status == 'Menunggu')
        .length;
    final pendingLetters = letterProv.letters
        .where((l) => l.status == 'menunggu')
        .length;

    return SectionCard(
      title: 'Notifikasi',
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: _NotificationTile(
                icon: Icons.report,
                count: pendingComplaints,
                label: 'Pengaduan Baru',
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ComplaintsScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NotificationTile(
                icon: Icons.description,
                count: pendingLetters,
                label: 'Pengajuan Surat',
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminLetterScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 28, color: color),
                if (count > 0)
                  Positioned(
                    right: -8,
                    top: -8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: TextStyle(
                          color: theme.colorScheme.onError,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockStatsCard extends StatelessWidget {
  final List<String> blocks;
  final Map<String, int> blockCounts;
  final UserProvider userProv;
  final ThemeData theme;

  const _BlockStatsCard({
    required this.blocks,
    required this.blockCounts,
    required this.userProv,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final total = blockCounts.values.fold(0, (a, b) => a + b);
    return SectionCard(
      icon: Icons.bar_chart,
      title: 'Statistik Warga',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: blocks.map((b) {
              final count = blockCounts[b] ?? 0;
              return Column(
                children: [
                  Text(
                    'Blok $b',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: count),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Text(
                      '$value',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    'warga',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const Divider(),
          Center(
            child: TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: total),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Text(
                'Total: $value warga terdaftar',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingAgenda extends StatefulWidget {
  final AgendaProvider agendaProv;
  final ThemeData theme;

  const _UpcomingAgenda({
    required this.agendaProv,
    required this.theme,
  });

  @override
  State<_UpcomingAgenda> createState() => _UpcomingAgendaState();
}

class _UpcomingAgendaState extends State<_UpcomingAgenda> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<String, List<dynamic>> _eventsByDate = {};
  int _eventVersion = 0;

  @override
  void initState() {
    super.initState();
    _buildEventMap();
  }

  @override
  void didUpdateWidget(_UpcomingAgenda old) {
    super.didUpdateWidget(old);
    _buildEventMap();
    setState(() {});
  }

  void _buildEventMap() {
    final events = <String, List<dynamic>>{};
    for (final a in widget.agendaProv.agendaList) {
      events.putIfAbsent(a.date, () => []).add(a);
    }
    _eventsByDate = events;
    _eventVersion++;
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    final key =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return _eventsByDate[key] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _selectedDay != null ? _getEventsForDay(_selectedDay!) : <dynamic>[];

    return Card(
      color: widget.theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event,
                    color: widget.theme.colorScheme.onTertiaryContainer),
                const SizedBox(width: 8),
                Text(
                  'Agenda',
                  style: widget.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: widget.theme.colorScheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TableCalendar(
              key: ValueKey('cal_$_eventVersion'),
              firstDay: DateTime.now().subtract(const Duration(days: 30)),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              locale: 'id',
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: widget.theme.colorScheme.onTertiaryContainer,
                ),
                leftChevronIcon: Icon(Icons.chevron_left,
                    color: widget.theme.colorScheme.onTertiaryContainer),
                rightChevronIcon: Icon(Icons.chevron_right,
                    color: widget.theme.colorScheme.onTertiaryContainer),
              ),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  if (events.isEmpty) return const SizedBox();
                  return Container(
                    alignment: Alignment.center,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: widget.theme.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
              calendarStyle: CalendarStyle(
                isTodayHighlighted: true,
                todayDecoration: BoxDecoration(
                  color: widget.theme.colorScheme.tertiary,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: widget.theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                cellMargin: const EdgeInsets.all(2),
              ),
              eventLoader: _getEventsForDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
              onPageChanged: (focused) {
                _focusedDay = focused;
              },
              calendarFormat: CalendarFormat.month,
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
            ),
            if (selectedEvents.isNotEmpty) ...[
              const Divider(),
              ...selectedEvents.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: widget.theme.colorScheme.tertiary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            a.time.isNotEmpty ? a.time : 'All day',
                            style: TextStyle(
                                fontSize: 10,
                                color: widget.theme.colorScheme.onTertiary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                              if (a.location.isNotEmpty)
                                Text(a.location,
                                    style: const TextStyle(fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AgendaScreen()),
                  );
                },
                child: const Text('Lihat Semua'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementModel announcement;

  const _AnnouncementCard({required this.announcement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              announcement.title,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              announcement.body,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  announcement.author,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                Text(
                  announcement.date,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
