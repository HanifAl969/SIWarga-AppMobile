import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<UserModel> _users = [];

  List<UserModel> get users => _users;
  List<UserModel> get pendingUsers =>
      _users.where((u) => u.status.value == 'pending').toList();
  List<UserModel> get approvedUsers =>
      _users.where((u) => u.status.value == 'approved' && u.role != UserRole.superadmin).toList();

  Future<void> loadUsers() async {
    final db = await _db.database;
    final rows = await db.query('users', orderBy: 'createdAt DESC');
    _users = rows.map((r) => UserModel.fromDb(r)).toList();
    notifyListeners();
  }

  Future<bool> isNameTaken(String name) async {
    final db = await _db.database;
    final rows = await db.query('users', where: 'name = ?', whereArgs: [name]);
    return rows.isNotEmpty;
  }

  Future<String?> register(String name, String house, String blok, String ktp,
      String kk, String password, {String? housePhoto}) async {
    final db = await _db.database;
    final existing =
        await db.query('users', where: 'name = ?', whereArgs: [name]);
    if (existing.isNotEmpty) return 'Nama sudah digunakan';

    final hashed = sha256.convert(utf8.encode(password)).toString();
    await db.insert('users', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name,
      'house': house,
      'blok': blok,
      'ktp': ktp,
      'kk': kk,
      'password': hashed,
      'role': 'warga',
      'status': 'pending',
      'profilePhoto': null,
      'housePhoto': housePhoto,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await loadUsers();
    return null;
  }

  Future<void> approveUser(String id) async {
    final db = await _db.database;
    await db.update('users', {'status': 'approved'},
        where: 'id = ?', whereArgs: [id]);
    await loadUsers();
  }

  Future<void> rejectUser(String id) async {
    final db = await _db.database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
    await loadUsers();
  }

  Future<void> updateRole(String id, String role) async {
    final db = await _db.database;
    await db.update('users', {'role': role},
        where: 'id = ?', whereArgs: [id]);
    await loadUsers();
  }

  Future<void> deleteUser(String id) async {
    final db = await _db.database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
    await loadUsers();
  }

  Future<void> updateProfile(String id, String name, String house, String blok,
      String ktp, String kk,
      {String? profilePhoto, String? housePhoto}) async {
    final db = await _db.database;
    final values = <String, dynamic>{
      'name': name,
      'house': house,
      'blok': blok,
      'ktp': ktp,
      'kk': kk,
    };
    if (profilePhoto != null) values['profilePhoto'] = profilePhoto;
    if (housePhoto != null) values['housePhoto'] = housePhoto;
    await db.update('users', values, where: 'id = ?', whereArgs: [id]);
    await loadUsers();
  }

  Future<void> updatePassword(String id, String newPassword) async {
    final db = await _db.database;
    final hashed = sha256.convert(utf8.encode(newPassword)).toString();
    await db.update('users', {'password': hashed},
        where: 'id = ?', whereArgs: [id]);
  }

  List<UserModel> getUsersByBlock(String blok) =>
      _users.where((u) => u.blok == blok && u.status.value == 'approved' && u.role != UserRole.superadmin).toList()
        ..sort((a, b) => a.house.compareTo(b.house));

  String? getUserName(String userId) {
    final user = _users.where((u) => u.id == userId);
    return user.isNotEmpty ? user.first.name : null;
  }

  Future<void> addUser(String name, String house, String blok, String ktp,
      String kk, String password, String role) async {
    final db = await _db.database;
    final hashed = sha256.convert(utf8.encode(password)).toString();
    await db.insert('users', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name,
      'house': house,
      'blok': blok,
      'ktp': ktp,
      'kk': kk,
      'password': hashed,
      'role': role,
      'status': 'approved',
      'profilePhoto': null,
      'housePhoto': null,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await loadUsers();
  }
}
