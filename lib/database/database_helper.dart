import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  static Database? _database;
  static final Completer<void> _ready = Completer<void>();

  DatabaseHelper._();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    await _ready.future;
    if (_database == null) throw Exception('Database not initialized');
    return _database!;
  }

  static Future<void> ensureInitialized() async {
    if (_database != null) return;
    final path = join(await getDatabasesPath(), 'siwarga.db');
    _database = await openDatabase(
      path,
      version: 9,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    _ready.complete();
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        house TEXT NOT NULL,
        blok TEXT NOT NULL DEFAULT 'A',
        ktp TEXT NOT NULL DEFAULT '',
        kk TEXT NOT NULL DEFAULT '',
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'warga',
        status TEXT NOT NULL DEFAULT 'pending',
        profilePhoto TEXT,
        housePhoto TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE complaints (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Menunggu',
        date TEXT NOT NULL,
        imagePath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE announcements (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        date TEXT NOT NULL,
        author TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE lapaks (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL DEFAULT '',
        businessName TEXT NOT NULL,
        ownerName TEXT NOT NULL,
        description TEXT NOT NULL,
        phone TEXT NOT NULL,
        category TEXT NOT NULL,
        openHours TEXT NOT NULL,
        address TEXT NOT NULL,
        imagePaths TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE iuran (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        month TEXT NOT NULL,
        year INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        isPaid INTEGER NOT NULL DEFAULT 0,
        paidAmount INTEGER,
        paidDate TEXT,
        nama TEXT NOT NULL DEFAULT 'Iuran Bulanan'
      )
    ''');

    await db.execute('''
      CREATE TABLE rw_info (
        id INTEGER PRIMARY KEY DEFAULT 1,
        rt TEXT NOT NULL DEFAULT 'RT 03',
        rw TEXT NOT NULL DEFAULT 'RW 07',
        ketuaRT TEXT NOT NULL DEFAULT 'Slamet',
        ketuaRW TEXT NOT NULL DEFAULT 'Hartono',
        totalWarga INTEGER NOT NULL DEFAULT 120,
        totalKK INTEGER NOT NULL DEFAULT 35,
        alamatKantor TEXT NOT NULL DEFAULT 'Jl. Merdeka No. 1',
        kontak TEXT NOT NULL DEFAULT '0812-3456-7890',
        ketuaRTPhoto TEXT,
        ketuaRWPhoto TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY,
        userId TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE communities (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        photoPath TEXT,
        schedule TEXT,
        ketuaId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active'
      )
    ''');

    await db.execute('''
      CREATE TABLE community_members (
        id TEXT PRIMARY KEY,
        communityId TEXT NOT NULL,
        userId TEXT NOT NULL,
        joinedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE community_threads (
        id TEXT PRIMARY KEY,
        communityId TEXT NOT NULL,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE community_comments (
        id TEXT PRIMARY KEY,
        threadId TEXT NOT NULL,
        userId TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE agenda (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        date TEXT NOT NULL,
        time TEXT NOT NULL DEFAULT '',
        location TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE letters (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL DEFAULT '',
        letterType TEXT NOT NULL,
        reason TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'menunggu',
        date TEXT NOT NULL,
        adminNote TEXT,
        filePath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE lapak_items (
        id TEXT PRIMARY KEY,
        lapakId TEXT NOT NULL,
        name TEXT NOT NULL,
        price INTEGER NOT NULL DEFAULT 0,
        description TEXT NOT NULL DEFAULT '',
        imagePath TEXT
      )
    ''');

    _insertSeedData(db);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE users ADD COLUMN ktp TEXT DEFAULT ''");
      await db.execute('ALTER TABLE users ADD COLUMN profilePhoto TEXT');
      await db.execute("ALTER TABLE lapaks ADD COLUMN userName TEXT DEFAULT ''");
    }
    if (oldVersion < 3) {
      await db.execute("ALTER TABLE users ADD COLUMN kk TEXT DEFAULT ''");
      await db.execute('ALTER TABLE users ADD COLUMN housePhoto TEXT');
    }
    if (oldVersion < 4) {
      await db.execute("ALTER TABLE users ADD COLUMN blok TEXT DEFAULT 'A'");
      await db.execute("ALTER TABLE iuran ADD COLUMN blok TEXT DEFAULT 'A'");
    }
    if (oldVersion < 5) {
      await db.execute('DROP TABLE IF EXISTS iuran');
      await db.execute('''
        CREATE TABLE iuran (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          month TEXT NOT NULL,
          year INTEGER NOT NULL,
          amount INTEGER NOT NULL,
          isPaid INTEGER NOT NULL DEFAULT 0,
          paidAmount INTEGER,
          paidDate TEXT
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute('''
        CREATE TABLE communities (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '',
          photoPath TEXT,
          schedule TEXT,
          ketuaId TEXT NOT NULL,
          createdAt TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'active'
        )
      ''');
      await db.execute('''
        CREATE TABLE community_members (
          id TEXT PRIMARY KEY,
          communityId TEXT NOT NULL,
          userId TEXT NOT NULL,
          joinedAt TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE community_threads (
          id TEXT PRIMARY KEY,
          communityId TEXT NOT NULL,
          userId TEXT NOT NULL,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE community_comments (
          id TEXT PRIMARY KEY,
          threadId TEXT NOT NULL,
          userId TEXT NOT NULL,
          content TEXT NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE agenda (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '',
          date TEXT NOT NULL,
          time TEXT NOT NULL DEFAULT '',
          location TEXT NOT NULL DEFAULT ''
        )
      ''');
      await db.execute('''
        CREATE TABLE letters (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          userName TEXT NOT NULL DEFAULT '',
          letterType TEXT NOT NULL,
          reason TEXT NOT NULL DEFAULT '',
          status TEXT NOT NULL DEFAULT 'menunggu',
          date TEXT NOT NULL,
          adminNote TEXT,
          filePath TEXT
        )
      ''');
    }
    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE lapak_items (
          id TEXT PRIMARY KEY,
          lapakId TEXT NOT NULL,
          name TEXT NOT NULL,
          price INTEGER NOT NULL DEFAULT 0,
          description TEXT NOT NULL DEFAULT '',
          imagePath TEXT
        )
      ''');
    }
    if (oldVersion < 9) {
      await db.execute("ALTER TABLE rw_info ADD COLUMN ketuaRTPhoto TEXT");
      await db.execute("ALTER TABLE rw_info ADD COLUMN ketuaRWPhoto TEXT");
      await db.execute("ALTER TABLE iuran ADD COLUMN nama TEXT DEFAULT 'Iuran Bulanan'");
    }
  }

  static Future<void> _insertSeedData(Database db) async {
    final hashed = sha256.convert(utf8.encode('admin123')).toString();
    await db.insert('users', {
      'id': 'superadmin',
      'name': 'superadmin',
      'house': '00',
      'blok': 'A',
      'ktp': '',
      'kk': '',
      'password': hashed,
      'role': 'superadmin',
      'status': 'approved',
      'profilePhoto': null,
      'housePhoto': null,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await db.insert('rw_info', {
      'id': 1,
      'rt': 'RT 03',
      'rw': 'RW 07',
      'ketuaRT': 'Slamet',
      'ketuaRW': 'Hartono',
      'totalWarga': 120,
      'totalKK': 35,
      'alamatKantor': 'Jl. Merdeka No. 1',
      'kontak': '0812-3456-7890',
    });
    await db.insert('announcements', {
      'id': '1',
      'title': 'Selamat Datang di SiWarga',
      'body':
          'Aplikasi SiWarga resmi diluncurkan! Gunakan aplikasi ini untuk melihat pengumuman, melapor kerusakan, cek iuran, dan jelajahi lapak warga.',
      'date': '12 Juli 2026',
      'author': 'Pengurus RT',
    });
    await db.insert('announcements', {
      'id': '2',
      'title': 'Jadwal Gotong Royong',
      'body':
          'Gotong royong bulanan akan dilaksanakan pada hari Minggu, 20 Juli 2026 pukul 06.00 WIB. Diharapkan partisipasi seluruh warga.',
      'date': '10 Juli 2026',
      'author': 'Ketua RT',
    });
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('session');
  }

  Future<void> setSession(String userId) async {
    final db = await database;
    await db.delete('session');
    await db.insert('session', {'id': 1, 'userId': userId});
  }

  Future<String?> getSessionUserId() async {
    final db = await database;
    final rows = await db.query('session', where: 'id = 1');
    if (rows.isNotEmpty) {
      return rows.first['userId'] as String?;
    }
    return null;
  }
}
