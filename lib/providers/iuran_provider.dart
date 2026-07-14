import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/iuran_model.dart';

class IuranProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<IuranModel> _allIuran = [];

  List<IuranModel> get allIuran => _allIuran;

  List<IuranModel> iuranByUser(String userId) =>
      _allIuran.where((i) => i.userId == userId).toList();

  Future<void> loadAllIuran() async {
    final db = await _db.database;
    final rows = await db.query('iuran', orderBy: 'year ASC, month ASC');
    _allIuran = rows.map((r) => IuranModel.fromDb(r)).toList();
    notifyListeners();
  }

  Future<void> markAsPaid(String id) async {
    final db = await _db.database;
    final iuran = _allIuran.firstWhere((i) => i.id == id);
    await db.update(
      'iuran',
      {
        'isPaid': 1,
        'paidAmount': iuran.amount,
        'paidDate':
            '${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year}',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadAllIuran();
  }

  Future<void> markAsUnpaid(String id) async {
    final db = await _db.database;
    await db.update(
      'iuran',
      {'isPaid': 0, 'paidAmount': null, 'paidDate': null},
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadAllIuran();
  }

  Future<void> updateAmount(String id, int newAmount) async {
    final db = await _db.database;
    await db.update(
      'iuran',
      {'amount': newAmount},
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadAllIuran();
  }

  Future<void> updateIuranNominal(String id, int newAmount) =>
      updateAmount(id, newAmount);

  Future<bool> generateForUser(
      String userId, int year, int amount, {String nama = 'Iuran Bulanan'}) async {
    final db = await _db.database;
    final existing = await db.query('iuran',
        where: 'userId = ? AND year = ? AND nama = ?',
        whereArgs: [userId, year, nama]);
    if (existing.isNotEmpty) return false;

    final safeNama = _safeNama(nama);
    for (int i = 0; i < 12; i++) {
      final month = (i + 1).toString().padLeft(2, '0');
      await db.insert('iuran', {
        'id': '$userId-$year-$month-$safeNama',
        'userId': userId,
        'month': month,
        'year': year,
        'amount': amount,
        'isPaid': 0,
        'paidAmount': null,
        'paidDate': null,
        'nama': nama,
      });
    }
    await loadAllIuran();
    return true;
  }

  Future<int> generateForUsers(
      List<String> userIds, int year, int amount, {String nama = 'Iuran Bulanan'}) async {
    int count = 0;
    for (final uid in userIds) {
      final created = await generateForUser(uid, year, amount, nama: nama);
      if (created) count++;
    }
    return count;
  }

  String _safeNama(String nama) {
    return nama.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_').toLowerCase();
  }

  Future<void> deleteIuranRecord(String id) async {
    final db = await _db.database;
    await db.delete('iuran', where: 'id = ?', whereArgs: [id]);
    await loadAllIuran();
  }

  Future<void> deleteIuranBatch(String nama, int year) async {
    final db = await _db.database;
    await db.delete('iuran',
        where: 'nama = ? AND year = ?', whereArgs: [nama, year]);
    await loadAllIuran();
  }

  Future<void> updateBatchNominal(String nama, int year, int newAmount) async {
    final db = await _db.database;
    await db.update('iuran', {'amount': newAmount},
        where: 'nama = ? AND year = ?', whereArgs: [nama, year]);
    await loadAllIuran();
  }

  List<Map<String, dynamic>> getIuranBatches() {
    final batchMap = <String, Map<String, dynamic>>{};
    for (final i in _allIuran) {
      final key = '${i.nama}|${i.year}';
      if (!batchMap.containsKey(key)) {
        batchMap[key] = {
          'nama': i.nama,
          'year': i.year,
          'totalNominal': 0,
          'userCount': 0,
          'paidCount': 0,
        };
      }
      batchMap[key]!['totalNominal'] =
          (batchMap[key]!['totalNominal'] as int) + (i.isPaid ? i.paidAmount ?? i.amount : i.amount);
      batchMap[key]!['userCount'] = (batchMap[key]!['userCount'] as int) + 1;
      if (i.isPaid) {
        batchMap[key]!['paidCount'] = (batchMap[key]!['paidCount'] as int) + 1;
      }
    }
    return batchMap.values.toList();
  }

  int totalForUser(String userId) => _allIuran
      .where((i) => i.userId == userId)
      .fold(0, (sum, i) => sum + i.amount);

  int paidCountForUser(String userId) =>
      _allIuran.where((i) => i.userId == userId && i.isPaid).length;

  int unpaidCountForUser(String userId) =>
      _allIuran.where((i) => i.userId == userId && !i.isPaid).length;

  int totalPaidForUser(String userId) => _allIuran
      .where((i) => i.userId == userId && i.isPaid)
      .fold(0, (sum, i) => sum + i.amount);

  int get totalPaid =>
      _allIuran.where((i) => i.isPaid).fold(0, (sum, i) => sum + i.amount);

  int get totalUnpaid =>
      _allIuran.where((i) => !i.isPaid).fold(0, (sum, i) => sum + i.amount);

  String _monthName(int m) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[m - 1];
  }
}
