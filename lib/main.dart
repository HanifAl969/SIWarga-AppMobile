import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'database/database_helper.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/announcement_provider.dart';
import 'providers/community_provider.dart';
import 'providers/complaint_provider.dart';
import 'providers/iuran_provider.dart';
import 'providers/lapak_provider.dart';
import 'providers/rw_info_provider.dart';
import 'providers/agenda_provider.dart';
import 'providers/letter_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id');
  await DatabaseHelper.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
        ChangeNotifierProvider(create: (_) => IuranProvider()),
        ChangeNotifierProvider(create: (_) => LapakProvider()),
        ChangeNotifierProvider(create: (_) => RwInfoProvider()),
        ChangeNotifierProvider(create: (_) => AgendaProvider()),
        ChangeNotifierProvider(create: (_) => LetterProvider()),
      ],
      child: const SiWargaApp(),
    ),
  );
}

class SiWargaApp extends StatefulWidget {
  const SiWargaApp({super.key});

  @override
  State<SiWargaApp> createState() => _SiWargaAppState();
}

class _SiWargaAppState extends State<SiWargaApp> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final auth = context.read<AuthProvider>();
        final announcement = context.read<AnnouncementProvider>();
        final community = context.read<CommunityProvider>();
        final complaint = context.read<ComplaintProvider>();
        final iuran = context.read<IuranProvider>();
        final lapak = context.read<LapakProvider>();
        final rwInfo = context.read<RwInfoProvider>();
        final users = context.read<UserProvider>();
        final agenda = context.read<AgendaProvider>();
        final letter = context.read<LetterProvider>();

        await auth.restoreSession();
        await Future.wait([
          announcement.loadAnnouncements(),
          community.loadCommunities(),
          complaint.loadComplaints(),
          iuran.loadAllIuran(),
          lapak.loadLapaks(),
          rwInfo.loadInfo(),
          users.loadUsers(),
          agenda.loadAgenda(),
          letter.loadLetters(),
        ]);
      } catch (e) {
        // data will be empty but app still works
      }
      if (mounted) setState(() => _initialized = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiWarga',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id', ''),
        Locale('en', ''),
      ],
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (!_initialized) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (auth.isLoggedIn) {
            return const MainScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}
