import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/page_transitions.dart';
import 'add_complaint_screen.dart';
import 'add_lapak_screen.dart';
import 'admin_verify_screen.dart';
import 'communities_screen.dart';
import 'complaints_screen.dart';
import 'home_screen.dart';
import 'iuran_screen.dart';
import 'lapak_screen.dart';
import 'profile_screen.dart';
import 'user_management_screen.dart';
import 'letter_screen.dart';
import 'admin_letter_screen.dart';
import 'agenda_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final _screens = const [
    HomeScreen(),
    IuranScreen(),
    LapakScreen(),
    CommunitiesScreen(),
  ];

  void _showAddOptions(BuildContext context) {
    final auth = context.read<AuthProvider>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.store),
              title: const Text('Tambah Lapak'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context,
                    slideInRoute(const AddLapakScreen()));
              },
            ),
            if (!auth.isAdmin)
              ListTile(
                leading: const Icon(Icons.report),
                title: const Text('Lapor Masalah'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context,
                      slideInRoute(const AddComplaintScreen()));
                },
              ),
            if (!auth.isAdmin)
              ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Ajukan Surat'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context,
                    slideInRoute(const LetterScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SiWarga'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profil Saya',
            onPressed: () {
              Navigator.push(context,
                  slideInRoute(const ProfileScreen()));
            },
          ),
          if (auth.isAdmin)
            PopupMenuButton<String>(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Panel Admin',
              onSelected: (value) {
                switch (value) {
                  case 'verify':
                    Navigator.push(context,
                        slideInRoute(const AdminVerifyScreen()));
                    break;
                  case 'complaints':
                    Navigator.push(context,
                        slideInRoute(const ComplaintsScreen()));
                    break;
                  case 'users':
                    Navigator.push(context,
                        slideInRoute(const UserManagementScreen()));
                    break;
                  case 'letters':
                    Navigator.push(context,
                        slideInRoute(const AdminLetterScreen()));
                    break;
                  case 'agenda':
                    Navigator.push(context,
                        slideInRoute(const AgendaScreen()));
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'verify',
                  child: ListTile(
                    leading: Icon(Icons.verified_user),
                    title: Text('Verifikasi Warga'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'complaints',
                  child: ListTile(
                    leading: Icon(Icons.report),
                    title: Text('Daftar Pengaduan'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'letters',
                  child: ListTile(
                    leading: Icon(Icons.description),
                    title: Text('Pengajuan Surat'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'agenda',
                  child: ListTile(
                    leading: Icon(Icons.event),
                    title: Text('Atur Agenda'),
                  ),
                ),
                if (auth.isSuperadmin)
                  const PopupMenuItem(
                    value: 'users',
                    child: ListTile(
                      leading: Icon(Icons.people),
                      title: Text('Manajemen User'),
                    ),
                  ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: _screens[_selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.money), label: 'Iuran'),
          NavigationDestination(icon: Icon(Icons.store), label: 'Lapak'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Komunitas'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOptions(context),
        tooltip: 'Tambah',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
