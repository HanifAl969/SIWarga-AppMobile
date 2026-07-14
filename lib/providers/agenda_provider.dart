import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/agenda_model.dart';

class AgendaProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<AgendaModel> _agendaList = [];

  List<AgendaModel> get agendaList => _agendaList;

  List<AgendaModel> get upcomingAgenda {
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final sorted = List<AgendaModel>.from(_agendaList);
    sorted.sort((a, b) => a.date.compareTo(b.date));
    return sorted.where((a) => a.date.compareTo(todayStr) >= 0).take(3).toList();
  }

  Future<void> loadAgenda() async {
    final db = await _db.database;
    final rows = await db.query('agenda', orderBy: 'date ASC');
    _agendaList = rows.map((r) => AgendaModel.fromDb(r)).toList();
    notifyListeners();
  }

  Future<void> addAgenda(AgendaModel agenda) async {
    final db = await _db.database;
    await db.insert('agenda', agenda.toDb());
    await loadAgenda();
  }

  Future<void> updateAgenda(AgendaModel agenda) async {
    final db = await _db.database;
    await db.update('agenda', agenda.toDb(), where: 'id = ?', whereArgs: [agenda.id]);
    await loadAgenda();
  }

  Future<void> deleteAgenda(String id) async {
    final db = await _db.database;
    await db.delete('agenda', where: 'id = ?', whereArgs: [id]);
    await loadAgenda();
  }
}
