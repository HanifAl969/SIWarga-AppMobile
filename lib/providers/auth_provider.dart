import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  String get userName => _currentUser?.name ?? '';
  String get userHouse => _currentUser?.house ?? '';
  String get userBlock => _currentUser?.blok ?? '';
  String get userRole => _currentUser?.role.value ?? 'warga';
  bool get isAdmin =>
      _currentUser?.role.value == 'admin' ||
      _currentUser?.role.value == 'superadmin';
  bool get isSuperadmin => _currentUser?.role.value == 'superadmin';
  String get userId => _currentUser?.id ?? '';

  Future<bool> isNameTaken(String name) async {
    final db = await _db.database;
    final rows = await db.query('users', where: 'name = ?', whereArgs: [name]);
    return rows.isNotEmpty;
  }

  Future<UserModel?> login(String name, String password) async {
    final db = await _db.database;
    final hashed = sha256.convert(utf8.encode(password)).toString();
    final rows = await db.query(
      'users',
      where: 'name = ? AND password = ?',
      whereArgs: [name, hashed],
    );
    if (rows.isEmpty) return null;
    final user = UserModel.fromDb(rows.first);
    _currentUser = user;
    if (user.status.value == 'approved') {
      await _db.setSession(user.id);
    }
    notifyListeners();
    return user;
  }

  Future<void> restoreSession() async {
    final userId = await _db.getSessionUserId();
    if (userId != null) {
      final db = await _db.database;
      final rows =
          await db.query('users', where: 'id = ?', whereArgs: [userId]);
      if (rows.isNotEmpty) {
        _currentUser = UserModel.fromDb(rows.first);
        notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    await _db.clearSession();
    _currentUser = null;
    notifyListeners();
  }
}
