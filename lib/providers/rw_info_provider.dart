import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/rw_info_model.dart';

class RwInfoProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  RwInfoModel _info = RwInfoModel();

  RwInfoModel get info => _info;

  Future<void> loadInfo() async {
    final db = await _db.database;
    final rows = await db.query('rw_info', where: 'id = 1');
    if (rows.isNotEmpty) {
      _info = RwInfoModel.fromDb(rows.first);
    }
    notifyListeners();
  }

  Future<void> updateInfo(RwInfoModel newInfo) async {
    final db = await _db.database;
    await db.update(
      'rw_info',
      newInfo.toDb(),
      where: 'id = 1',
    );
    _info = newInfo;
    notifyListeners();
  }
}
