import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lapak_model.dart';
import '../providers/auth_provider.dart';
import '../providers/lapak_provider.dart';
import '../widgets/empty_state.dart';
import 'add_lapak_item_screen.dart';
import 'add_lapak_screen.dart';

class LapakDetailScreen extends StatelessWidget {
  final LapakModel lapak;

  const LapakDetailScreen({super.key, required this.lapak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final lapakProv = context.watch<LapakProvider>();
    final lapaksList = lapakProv.lapaks;
    final currentLapak = lapaksList.firstWhere(
      (l) => l.id == lapak.id,
      orElse: () => lapak,
    );
    final items = lapakProv.itemsForLapak(currentLapak.id);
    final canEdit = currentLapak.userId == auth.userId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Lapak'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Lapak',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddLapakScreen(lapak: currentLapak),
                  ),
                );
              },
            ),
          if (canEdit)
            IconButton(
              icon: Icon(Icons.delete, color: theme.colorScheme.error),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Hapus Lapak'),
                    content: Text(
                        'Yakin ingin menghapus ${currentLapak.businessName}?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () {
                          context
                              .read<LapakProvider>()
                              .deleteLapak(currentLapak.id);
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.red),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (currentLapak.imagePaths.isNotEmpty) ...[
            SizedBox(
              height: 250,
              child: PageView.builder(
                itemCount: currentLapak.imagePaths.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Hero(
                        tag: 'lapak_img_${currentLapak.id}_$index',
                        child: Image.file(
                          File(currentLapak.imagePaths[index]),
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(currentLapak.businessName,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Chip(
            label: Text(currentLapak.category),
            backgroundColor: theme.colorScheme.primaryContainer,
            side: BorderSide.none,
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '${lapakProv.itemCountForLapak(currentLapak.id)} item tersedia',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (currentLapak.userName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.person_outline,
                      size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text('Dijual oleh: ',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                  Text(currentLapak.userName,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          _InfoRow(
              icon: Icons.person,
              label: 'Pemilik',
              value: currentLapak.ownerName),
          const SizedBox(height: 8),
          _InfoRow(
              icon: Icons.phone,
              label: 'Kontak',
              value: currentLapak.phone),
          const SizedBox(height: 8),
          _InfoRow(
              icon: Icons.access_time,
              label: 'Jam Buka',
              value: currentLapak.openHours),
          const SizedBox(height: 8),
          _InfoRow(
              icon: Icons.location_on,
              label: 'Alamat',
              value: currentLapak.address),
          const SizedBox(height: 16),
          Text('Deskripsi',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(currentLapak.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Daftar Item',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const Spacer(),
              if (canEdit)
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddLapakItemScreen(lapakId: currentLapak.id),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Item'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.inventory_2,
              title: 'Belum ada item',
            )
          else
            ...items.map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: item.imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(item.imagePath!),
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          )
                        : CircleAvatar(
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Icon(Icons.shopping_bag,
                                color: theme
                                    .colorScheme.onPrimaryContainer),
                          ),
                    title: Text(item.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: item.description.isNotEmpty
                        ? Text(item.description,
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)
                        : null,
                    trailing: Text(
                      'Rp ${item.price.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                )),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Hubungi ${currentLapak.ownerName}: ${currentLapak.phone}'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.chat),
              label: const Text('Hubungi Pemilik'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text('$label: ',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}
