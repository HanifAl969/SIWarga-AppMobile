import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/announcement_model.dart';

class AnnouncementProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<AnnouncementModel> _announcements = [];

  List<AnnouncementModel> get announcements => _announcements;

  Future<void> loadAnnouncements() async {
    final db = await _db.database;
    final rows = await db.query('announcements', orderBy: 'date DESC');
    _announcements = rows.map((r) => AnnouncementModel.fromJson(r)).toList();
    notifyListeners();
  }

  Future<void> addAnnouncement(AnnouncementModel announcement) async {
    final db = await _db.database;
    await db.insert('announcements', {
      'id': announcement.id,
      'title': announcement.title,
      'body': announcement.body,
      'date': announcement.date,
      'author': announcement.author,
    });
    await loadAnnouncements();
  }
}
