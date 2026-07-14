import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/complaint_model.dart';

class ComplaintProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<ComplaintModel> _complaints = [];

  List<ComplaintModel> get complaints => _complaints;

  Future<void> loadComplaints() async {
    final db = await _db.database;
    final rows = await db.query('complaints', orderBy: 'date DESC');
    _complaints = rows.map((r) => ComplaintModel.fromDb(r)).toList();
    notifyListeners();
  }

  Future<List<ComplaintModel>> getComplaintsByUser(String userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'complaints',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return rows.map((r) => ComplaintModel.fromDb(r)).toList();
  }

  Future<void> addComplaint(ComplaintModel complaint) async {
    final db = await _db.database;
    await db.insert('complaints', complaint.toDb());
    await loadComplaints();
  }

  Future<void> updateStatus(String id, String status) async {
    final db = await _db.database;
    await db.update(
      'complaints',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadComplaints();
  }

  Future<void> deleteComplaint(String id) async {
    final db = await _db.database;
    await db.delete('complaints', where: 'id = ?', whereArgs: [id]);
    await loadComplaints();
  }
}
