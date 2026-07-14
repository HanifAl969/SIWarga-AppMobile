import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/lapak_item_model.dart';
import '../models/lapak_model.dart';

class LapakProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<LapakModel> _lapaks = [];
  final Map<String, List<LapakItemModel>> _itemsByLapak = {};

  List<LapakModel> get lapaks => _lapaks;

  List<LapakItemModel> itemsForLapak(String lapakId) =>
      _itemsByLapak[lapakId] ?? [];

  int itemCountForLapak(String lapakId) =>
      (_itemsByLapak[lapakId] ?? []).length;

  int minPriceForLapak(String lapakId) {
    final items = _itemsByLapak[lapakId] ?? [];
    if (items.isEmpty) return 0;
    return items.map((i) => i.price).reduce((a, b) => a < b ? a : b);
  }

  int maxPriceForLapak(String lapakId) {
    final items = _itemsByLapak[lapakId] ?? [];
    if (items.isEmpty) return 0;
    return items.map((i) => i.price).reduce((a, b) => a > b ? a : b);
  }

  Future<void> loadLapaks() async {
    final db = await _db.database;
    final rows = await db.query('lapaks', orderBy: 'createdAt DESC');
    _lapaks = rows.map((r) => LapakModel.fromDb(r)).toList();
    for (final l in _lapaks) {
      await _loadItems(l.id);
    }
    notifyListeners();
  }

  Future<void> addLapak(LapakModel lapak) async {
    final db = await _db.database;
    await db.insert('lapaks', lapak.toDb());
    await loadLapaks();
  }

  Future<void> updateLapak(LapakModel lapak) async {
    final db = await _db.database;
    await db.update('lapaks', lapak.toDb(),
        where: 'id = ?', whereArgs: [lapak.id]);
    await loadLapaks();
  }

  Future<void> deleteLapak(String id) async {
    final db = await _db.database;
    await db.delete('lapaks', where: 'id = ?', whereArgs: [id]);
    await db.delete('lapak_items', where: 'lapakId = ?', whereArgs: [id]);
    _itemsByLapak.remove(id);
    await loadLapaks();
  }

  Future<void> _loadItems(String lapakId) async {
    final db = await _db.database;
    final rows = await db.query('lapak_items',
        where: 'lapakId = ?', whereArgs: [lapakId]);
    _itemsByLapak[lapakId] =
        rows.map((r) => LapakItemModel.fromDb(r)).toList();
  }

  Future<void> addItem(LapakItemModel item) async {
    final db = await _db.database;
    await db.insert('lapak_items', item.toDb());
    await _loadItems(item.lapakId);
    notifyListeners();
  }

  Future<void> deleteItem(String id, String lapakId) async {
    final db = await _db.database;
    await db.delete('lapak_items', where: 'id = ?', whereArgs: [id]);
    await _loadItems(lapakId);
    notifyListeners();
  }

  Future<void> updateItem(LapakItemModel item) async {
    final db = await _db.database;
    await db.update('lapak_items', item.toDb(),
        where: 'id = ?', whereArgs: [item.id]);
    await _loadItems(item.lapakId);
    notifyListeners();
  }
}
