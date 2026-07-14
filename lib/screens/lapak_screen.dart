import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/lapak_provider.dart';
import 'add_lapak_screen.dart';
import 'lapak_detail_screen.dart';
import '../widgets/empty_state.dart';

class LapakScreen extends StatelessWidget {
  const LapakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lapaks = context.watch<LapakProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: lapaks.lapaks.isEmpty
          ? const EmptyState(
              icon: Icons.store,
              title: 'Belum ada lapak',
              subtitle: 'Tekan + untuk buka lapak',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: lapaks.lapaks.length,
              itemBuilder: (context, index) {
                final l = lapaks.lapaks[index];
                final itemCount = lapaks.itemCountForLapak(l.id);
                final minPrice = lapaks.minPriceForLapak(l.id);
                final maxPrice = lapaks.maxPriceForLapak(l.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              LapakDetailScreen(lapak: l),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: l.imagePaths.isNotEmpty
                                ? Hero(
                                    tag: 'lapak_img_${l.id}_0',
                                    child: Image.file(
                                      File(l.imagePaths.first),
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    width: 80,
                                    height: 80,
                                    color:
                                        theme.colorScheme.primaryContainer,
                                    child: Icon(Icons.store,
                                        color: theme
                                            .colorScheme.onPrimaryContainer),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.businessName,
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(
                                          fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                  Text(
                                    l.category,
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(
                                            color:
                                                theme.colorScheme.primary),
                                  ),
                                  if (l.userName.isNotEmpty)
                                    Text(
                                      'oleh ${l.userName}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant),
                                    ),
                                  if (itemCount > 0) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '$itemCount item • Rp ${minPrice.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} - Rp ${maxPrice.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                              color: theme
                                                  .colorScheme.primary),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                Text(
                                  l.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddLapakScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
