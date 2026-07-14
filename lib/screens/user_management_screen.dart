import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/empty_state.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final approved = userProv.approvedUsers;
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen User'),
        actions: [
          if (auth.isSuperadmin)
            IconButton(
              icon: const Icon(Icons.person_add),
              tooltip: 'Tambah User',
              onPressed: () => _showAddUserDialog(context),
            ),
        ],
      ),
      body: approved.isEmpty
          ? const EmptyState(
              icon: Icons.people_outline,
              title: 'Belum ada warga terverifikasi',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: approved.length,
              itemBuilder: (context, index) {
                final user = approved[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        user.name[0].toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    title: Text(user.name),
                    subtitle: Text(
                        '${user.house} • ${user.role.label}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        final userProv = context.read<UserProvider>();
                        switch (value) {
                          case 'admin':
                            await userProv.updateRole(
                                user.id, UserRole.admin.value);
                            break;
                          case 'warga':
                            await userProv.updateRole(
                                user.id, UserRole.warga.value);
                            break;
                          case 'delete':
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Hapus User'),
                                content: Text(
                                    'Yakin ingin menghapus ${user.name}?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: const Text('Batal'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    style: FilledButton.styleFrom(
                                        backgroundColor: Colors.red),
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await userProv.deleteUser(user.id);
                            }
                            break;
                        }
                      },
                      itemBuilder: (_) => [
                        if (user.role.value != 'admin')
                          const PopupMenuItem(
                            value: 'admin',
                            child: ListTile(
                              leading: Icon(Icons.admin_panel_settings),
                              title: Text('Jadikan Admin'),
                            ),
                          ),
                        if (user.role.value == 'admin')
                          const PopupMenuItem(
                            value: 'warga',
                            child: ListTile(
                              leading: Icon(Icons.person),
                              title: Text('Jadikan Warga'),
                            ),
                          ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: ListTile(
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text('Hapus',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final nameC = TextEditingController();
    final houseC = TextEditingController();
    final ktpC = TextEditingController();
    final kkC = TextEditingController();
    final passC = TextEditingController();
    String selectedRole = 'warga';
    String selectedBlok = 'A';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah User Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: houseC,
                        decoration: const InputDecoration(
                          labelText: 'Nomor Rumah',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField(
                        initialValue: selectedBlok,
                        items: ['A', 'B', 'C', 'D']
                            .map((b) => DropdownMenuItem(
                                value: b, child: Text('Blok $b')))
                            .toList(),
                        onChanged: (v) =>
                            setDialogState(() => selectedBlok = v!),
                        decoration: const InputDecoration(
                          labelText: 'Blok',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ktpC,
                  decoration: const InputDecoration(
                    labelText: 'No. KTP (16 digit)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: kkC,
                  decoration: const InputDecoration(
                    labelText: 'No. KK (16 digit)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: passC,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField(
                  initialValue: selectedRole,
                  items: const [
                    DropdownMenuItem(value: 'warga', child: Text('Warga')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedRole = v!),
                  decoration: const InputDecoration(
                    labelText: 'Role',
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
                    houseC.text.trim().isEmpty ||
                    ktpC.text.trim().length < 16 ||
                    kkC.text.trim().length < 16 ||
                    passC.text.length < 6) {
                  return;
                }
                await context.read<UserProvider>().addUser(
                      nameC.text.trim(),
                      houseC.text.trim(),
                      selectedBlok,
                      ktpC.text.trim(),
                      kkC.text.trim(),
                      passC.text,
                      selectedRole,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('User berhasil ditambahkan'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
  }
}
