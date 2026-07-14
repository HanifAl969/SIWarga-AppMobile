import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../models/iuran_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/iuran_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/empty_state.dart';

class IuranScreen extends StatelessWidget {
  const IuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isAdmin) {
      return const _AdminIuranBody();
    }
    return const _WargaIuranBody();
  }
}

class _WargaIuranBody extends StatefulWidget {
  const _WargaIuranBody();

  @override
  State<_WargaIuranBody> createState() => _WargaIuranBodyState();
}

class _WargaIuranBodyState extends State<_WargaIuranBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IuranProvider>().loadAllIuran();
    });
  }

  @override
  Widget build(BuildContext context) {
    final iuran = context.watch<IuranProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    final userIuran = iuran.iuranByUser(auth.userId);
    final paidCount = iuran.paidCountForUser(auth.userId);
    final totalCount = userIuran.length;
    final totalPaid = iuran.totalPaidForUser(auth.userId);
    final totalAmount = userIuran.fold(0, (sum, i) => sum + i.amount);
    final remaining = totalAmount - totalPaid;

    if (userIuran.isEmpty) {
      return const EmptyState(
        icon: Icons.money_off,
        title: 'Belum ada data iuran',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'Rp ${totalAmount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total Iuran',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      label: 'Lunas',
                      value: '$paidCount bulan',
                      color: Colors.green,
                    ),
                    _StatItem(
                      label: 'Belum',
                      value: '${totalCount - paidCount} bulan',
                      color: Colors.red,
                    ),
                    _StatItem(
                      label: 'Total Bayar',
                      value:
                          'Rp ${totalPaid.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: remaining > 0
                        ? Colors.red.withValues(alpha: 0.1)
                        : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    remaining > 0
                        ? 'Belum Lunas: Rp ${remaining.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} / Rp ${totalAmount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}'
                        : 'Lunas semua!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: remaining > 0 ? Colors.red : Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ..._groupByYear(userIuran).entries.map((entry) {
          final year = entry.key;
          final yearItems = entry.value;
          final paidInYear = yearItems.where((i) => i.isPaid).length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('$year',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text(
                    '$paidInYear/${yearItems.length} lunas',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: paidInYear == yearItems.length
                          ? Colors.green
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Divider(),
              ...yearItems.map((i) => ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: i.isPaid
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.red.withValues(alpha: 0.1),
                      child: Icon(
                        i.isPaid ? Icons.check_circle : Icons.pending,
                        size: 16,
                        color: i.isPaid ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(i.monthName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 14)),
                    subtitle: Text(
                      i.nama,
                      style: TextStyle(
                          fontSize: 10,
                          color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Rp ${i.amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: i.isPaid
                                ? Colors.green
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        if (i.isPaid && i.paidDate != null)
                          Text(
                            i.paidDate!,
                            style: const TextStyle(fontSize: 9, color: Colors.green),
                          ),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
            ],
          );
        }),
      ],
    );
  }

  Map<int, List<IuranModel>> _groupByYear(List<IuranModel> items) {
    final map = <int, List<IuranModel>>{};
    for (final item in items) {
      map.putIfAbsent(item.year, () => []).add(item);
    }
    for (final key in map.keys) {
      map[key]!.sort((a, b) => a.month.compareTo(b.month));
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return {for (final e in sorted) e.key: e.value};
  }
}

class _AdminIuranBody extends StatefulWidget {
  const _AdminIuranBody();

  @override
  State<_AdminIuranBody> createState() => _AdminIuranBodyState();
}

class _AdminIuranBodyState extends State<_AdminIuranBody> {
  final List<String> _blocks = ['A', 'B', 'C', 'D'];
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IuranProvider>().loadAllIuran();
      context.read<UserProvider>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final iuranProv = context.watch<IuranProvider>();
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _generating ? null : () => _showGenerateDialog(context),
            icon: _generating
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.playlist_add),
            label: Text(_generating
                ? 'Mengenerate...'
                : 'Generate Iuran untuk Semua Warga'),
          ),
        ),
        if (iuranProv.allIuran.isEmpty) ...[
          const SizedBox(height: 24),
          Icon(Icons.money_off,
              size: 64, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            'Belum ada data iuran',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Generate iuran untuk memulai pencatatan iuran warga.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          const SizedBox(height: 16),
          _IuranTotalSummary(
              iuranProv: iuranProv, userProv: userProv, theme: theme),
          const SizedBox(height: 16),
          _IuranBatchList(iuranProv: iuranProv, theme: theme),
          const SizedBox(height: 16),
          ..._blocks.map((blok) {
            final usersInBlock = userProv.getUsersByBlock(blok)
                .where((u) => u.role != UserRole.superadmin)
                .toList();
            if (usersInBlock.isEmpty) return const SizedBox.shrink();
            return _BlockSection(
              blok: blok,
              users: usersInBlock,
              iuranProv: iuranProv,
              theme: theme,
            );
          }),
        ],
      ],
    );
  }

  void _showGenerateDialog(BuildContext context) {
    final namaC = TextEditingController(text: 'Iuran Bulanan');
    final yearC = TextEditingController(
        text: DateTime.now().year.toString());
    final amountC = TextEditingController();
    final amountNode = FocusNode();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Generate Iuran Semua Warga'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaC,
                decoration: const InputDecoration(
                  labelText: 'Nama Iuran',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yearC,
                decoration: const InputDecoration(
                  labelText: 'Tahun',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountC,
                focusNode: amountNode,
                decoration: const InputDecoration(
                  labelText: 'Nominal per Bulan',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _RupiahInputFormatter(),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: _generating ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: _generating
                  ? null
                  : () async {
                      final year = int.tryParse(yearC.text);
                      final raw =
                          amountC.text.replaceAll(RegExp(r'[^0-9]'), '');
                      final amount = int.tryParse(raw);
                      if (year == null || amount == null || amount <= 0) {
                        return;
                      }
                      final userProv = context.read<UserProvider>();
                      final allApproved = userProv.users
                          .where((u) =>
                              u.status.value == 'approved' &&
                              u.role != UserRole.superadmin)
                          .toList();
                      final ids = allApproved.map((u) => u.id).toList();
                      if (ids.isEmpty) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Tidak ada warga terverifikasi'),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                        return;
                      }
                      setState(() => _generating = true);
                      setDialogState(() {});
                      final iuranNama = namaC.text.trim().isEmpty
                          ? 'Iuran Bulanan'
                          : namaC.text.trim();
                      final count = await context
                          .read<IuranProvider>()
                          .generateForUsers(ids, year, amount, nama: iuranNama);
                      setState(() => _generating = false);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '$iuranNama $year dibuat untuk $count warga'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
              child: _generating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Generate'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockSection extends StatelessWidget {
  final String blok;
  final List<UserModel> users;
  final IuranProvider iuranProv;
  final ThemeData theme;

  const _BlockSection({
    required this.blok,
    required this.users,
    required this.iuranProv,
    required this.theme,
  });

  void _showIuranActions(
      BuildContext context, IuranProvider prov, dynamic iuran) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                iuran.isPaid ? Icons.undo : Icons.check_circle,
                color: iuran.isPaid ? Colors.orange : Colors.green,
              ),
              title: Text(iuran.isPaid ? 'Tandai Belum Lunas' : 'Tandai Lunas'),
              onTap: () {
                Navigator.pop(ctx);
                if (iuran.isPaid) {
                  prov.markAsUnpaid(iuran.id);
                } else {
                  prov.markAsPaid(iuran.id);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Ubah Nominal'),
              onTap: () {
                Navigator.pop(ctx);
                _editIuranNominal(context, prov, iuran);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Hapus Catatan'),
              onTap: () async {
                Navigator.pop(ctx);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Hapus Iuran'),
                    content: Text(
                        'Hapus iuran ${iuran.monthName} ${iuran.year}?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Batal')),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await prov.deleteIuranRecord(iuran.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editIuranNominal(
      BuildContext context, IuranProvider prov, dynamic iuran) {
    final controller = TextEditingController(text: '${iuran.amount}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nominal'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nominal',
            prefixText: 'Rp ',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            _RupiahInputFormatter(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final raw = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
              final amount = int.tryParse(raw);
              if (amount == null || amount <= 0) return;
              await prov.updateIuranNominal(iuran.id, amount);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPaidInBlock = users.fold<int>(
        0,
        (sum, u) =>
            sum + iuranProv.paidCountForUser(u.id));
    final totalItems = users.fold<int>(
        0,
        (sum, u) =>
            sum + iuranProv.iuranByUser(u.id).length);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Row(
          children: [
            Icon(Icons.home, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text('Blok $blok',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        subtitle: Text(
          '${users.length} warga • $totalPaidInBlock/$totalItems lunas',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        initiallyExpanded: false,
        childrenPadding:
            const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: users.map<Widget>((user) {
          final paidCount =
              iuranProv.paidCountForUser(user.id);
          final totalCount =
              iuranProv.iuranByUser(user.id).length;
          return ListTile(
            dense: true,
            leading: CircleAvatar(
              backgroundColor:
                  theme.colorScheme.primaryContainer,
              child: Text(
                user.name[0].toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color:
                      theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            title: Text(user.name,
                style: const TextStyle(fontSize: 14)),
            subtitle: Text(
                'Rumah No. ${user.house} • $paidCount/$totalCount lunas',
                style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.chevron_right,
                size: 18),
            onTap: () => _showUserIuranDetail(
                context, user.id, user.name),
          );
        }).toList(),
      ),
    );
  }

  void _showUserIuranDetail(
      BuildContext context, String userId, String userName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Consumer<IuranProvider>(
        builder: (context, iuranProv, _) {
          final userIuran = iuranProv.iuranByUser(userId);
          final years = userIuran
              .map((i) => i.year)
              .toSet()
              .toList()
            ..sort();
          return DraggableScrollableSheet(
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            minChildSize: 0.4,
            expand: false,
            builder: (context, scrollController) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  controller: scrollController,
                  children: [
                    Text(
                      'Iuran — $userName',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ...years.map((year) {
                      final yearItems = userIuran
                          .where((i) => i.year == year)
                          .toList()
                        ..sort(
                            (a, b) => a.month.compareTo(b.month));
                      final paidInYear =
                          yearItems.where((i) => i.isPaid).length;
                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('$year',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                          fontWeight:
                                              FontWeight.bold)),
                              const Spacer(),
                              Text(
                                '$paidInYear/${yearItems.length} lunas',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: paidInYear ==
                                              yearItems.length
                                          ? Colors.green
                                          : Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                          const Divider(),
                          ...yearItems.map((i) => ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: i.isPaid
                                      ? Colors.green
                                          .withValues(alpha: 0.2)
                                      : Colors.red
                                          .withValues(alpha: 0.1),
                                  child: Icon(
                                    i.isPaid
                                        ? Icons.check_circle
                                        : Icons.pending,
                                    size: 16,
                                    color: i.isPaid
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                title: Text(i.monthName,
                                    style: const TextStyle(
                                        fontWeight:
                                            FontWeight.w500,
                                        fontSize: 14)),
                                subtitle: i.isPaid
                                    ? Text(
                                        'Lunas • ${i.paidDate ?? ""}',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.green),
                                      )
                                    : null,
                                trailing: Text(
                                  'Rp ${i.amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontWeight:
                                            FontWeight.bold,
                                        color: i.isPaid
                                            ? Colors.green
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                      ),
                                ),
                                onTap: () =>
                                    _showIuranActions(
                                        context, iuranProv, i),
                              )),
                          const SizedBox(height: 8),
                        ],
                      );
                    }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _IuranTotalSummary extends StatelessWidget {
  final IuranProvider iuranProv;
  final UserProvider userProv;
  final ThemeData theme;

  const _IuranTotalSummary({
    required this.iuranProv,
    required this.userProv,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final superadminIds = userProv.users
        .where((u) => u.role == UserRole.superadmin)
        .map((u) => u.id)
        .toSet();
    final wargaIuran = iuranProv.allIuran
        .where((i) => !superadminIds.contains(i.userId))
        .toList();
    if (wargaIuran.isEmpty) return const SizedBox.shrink();

    final totalAll = wargaIuran.fold<int>(0, (s, i) => s + i.amount);
    final totalPaidAll = wargaIuran.where((i) => i.isPaid).fold<int>(0, (s, i) => s + i.amount);
    final paidCountAll = wargaIuran.where((i) => i.isPaid).length;
    final totalCountAll = wargaIuran.length;
    final remaining = totalAll - totalPaidAll;
    final userCount = userProv.users.where((u) => u.status.value == 'approved' && u.role != UserRole.superadmin).length;

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: totalAll),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Text(
                'Rp ${value.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Iuran Keseluruhan',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  label: 'Lunas',
                  value: '$paidCountAll bulan',
                  color: Colors.green,
                ),
                _StatItem(
                  label: 'Belum',
                  value: '${totalCountAll - paidCountAll} bulan',
                  color: Colors.red,
                ),
                _StatItem(
                  label: 'Total Bayar',
                  value:
                      'Rp ${totalPaidAll.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: remaining > 0
                    ? Colors.red.withValues(alpha: 0.1)
                    : Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                remaining > 0
                    ? 'Belum Lunas: Rp ${remaining.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} / Rp ${totalAll.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}'
                    : 'Lunas semua!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: remaining > 0 ? Colors.red : Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$userCount warga terdaftar',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final num = int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
    if (num != null) {
      return Column(
        children: [
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: num),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              value.replaceAllMapped(RegExp(r'[\d.]+'), (m) =>
                  v.toString().replaceAllMapped(
                      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                      (m) => '${m[1]}.')),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 16,
              ),
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
    }
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 16,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');
    final parsed = int.parse(digits);
    final formatted = _formatRupiah(parsed);
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatRupiah(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}

class _IuranBatchList extends StatelessWidget {
  final IuranProvider iuranProv;
  final ThemeData theme;

  const _IuranBatchList({
    required this.iuranProv,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final batches = iuranProv.getIuranBatches();
    if (batches.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Batch Iuran',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),
            ...batches.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${b['nama']} ${b['year']}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${b['userCount']} iuran • ${b['paidCount']} lunas • Rp ${_formatRupiah2(b['totalNominal'] as int)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18),
                        onPressed: () => _editBatch(context, b),
                        tooltip: 'Ubah nominal',
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, size: 18, color: Colors.red),
                        onPressed: () => _deleteBatch(context, b),
                        tooltip: 'Hapus batch',
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _editBatch(BuildContext context, Map<String, dynamic> batch) {
    final controller = TextEditingController(
      text: _formatRupiah2(batch['totalNominal'] as int),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nominal Batch'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nominal per Iuran',
            prefixText: 'Rp ',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            _RupiahInputFormatter(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final raw = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
              final amount = int.tryParse(raw);
              if (amount == null || amount <= 0) return;
              await iuranProv.updateBatchNominal(
                batch['nama'] as String,
                batch['year'] as int,
                amount,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteBatch(BuildContext context, Map<String, dynamic> batch) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Batch Iuran'),
        content: Text(
          'Yakin hapus semua iuran "${batch['nama']} ${batch['year']}" (${batch['userCount']} catatan)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await iuranProv.deleteIuranBatch(
                batch['nama'] as String,
                batch['year'] as int,
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  String _formatRupiah2(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}
