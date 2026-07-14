import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/community_comment_model.dart';
import '../models/community_model.dart';
import '../models/community_thread_model.dart';

class CommunityProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<CommunityModel> _communities = [];
  List<CommunityThreadModel> _threads = [];
  List<CommunityCommentModel> _comments = [];

  List<CommunityModel> get communities => _communities;

  Future<void> loadCommunities() async {
    final db = await _db.database;
    final rows = await db.query('communities',
        where: 'status = ?', whereArgs: ['active'], orderBy: 'createdAt DESC');
    _communities = rows.map((r) => CommunityModel.fromDb(r)).toList();

    for (final c in _communities) {
      final countResult = await db.rawQuery(
          'SELECT COUNT(*) as cnt FROM community_members WHERE communityId = ?',
          [c.id]);
      c.memberCount = (countResult.first['cnt'] as int?) ?? 0;
    }
    notifyListeners();
  }

  Future<bool> isMember(String communityId, String userId) async {
    final db = await _db.database;
    final rows = await db.query('community_members',
        where: 'communityId = ? AND userId = ?',
        whereArgs: [communityId, userId]);
    return rows.isNotEmpty;
  }

  Future<void> joinCommunity(String communityId, String userId) async {
    final db = await _db.database;
    final existing = await db.query('community_members',
        where: 'communityId = ? AND userId = ?',
        whereArgs: [communityId, userId]);
    if (existing.isNotEmpty) return;
    await db.insert('community_members', {
      'id': '$communityId-$userId',
      'communityId': communityId,
      'userId': userId,
      'joinedAt': DateTime.now().toIso8601String(),
    });
    await loadCommunities();
  }

  Future<void> leaveCommunity(String communityId, String userId) async {
    final db = await _db.database;
    await db.delete('community_members',
        where: 'communityId = ? AND userId = ?',
        whereArgs: [communityId, userId]);
    await loadCommunities();
  }

  Future<void> createCommunity(
    String name,
    String description,
    String? photoPath,
    String? schedule,
    String ketuaId,
  ) async {
    final db = await _db.database;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await db.insert('communities', {
      'id': id,
      'name': name,
      'description': description,
      'photoPath': photoPath,
      'schedule': schedule,
      'ketuaId': ketuaId,
      'createdAt': DateTime.now().toIso8601String(),
      'status': 'active',
    });
    await db.insert('community_members', {
      'id': '$id-$ketuaId',
      'communityId': id,
      'userId': ketuaId,
      'joinedAt': DateTime.now().toIso8601String(),
    });
    await loadCommunities();
  }

  Future<void> updateCommunity(
    String id, {
    String? name,
    String? description,
    String? photoPath,
    String? schedule,
  }) async {
    final db = await _db.database;
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    if (photoPath != null) data['photoPath'] = photoPath;
    if (schedule != null) data['schedule'] = schedule;
    if (data.isNotEmpty) {
      await db.update('communities', data, where: 'id = ?', whereArgs: [id]);
    }
    await loadCommunities();
  }

  Future<void> deleteCommunity(String id) async {
    final db = await _db.database;
    await db.update('communities', {'status': 'deleted'},
        where: 'id = ?', whereArgs: [id]);
    await loadCommunities();
  }

  Future<List<Map<String, dynamic>>> getMembers(String communityId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT cm.userId, u.name as userName
      FROM community_members cm
      JOIN users u ON u.id = cm.userId
      WHERE cm.communityId = ?
      ORDER BY u.name
    ''', [communityId]);
    return rows;
  }

  Future<List<CommunityThreadModel>> getThreads(String communityId) async {
    final db = await _db.database;
    final rows = await db.query('community_threads',
        where: 'communityId = ?',
        whereArgs: [communityId],
        orderBy: 'createdAt DESC');
    _threads = rows.map((r) => CommunityThreadModel.fromDb(r)).toList();

    for (final t in _threads) {
      final countResult = await db.rawQuery(
          'SELECT COUNT(*) as cnt FROM community_comments WHERE threadId = ?',
          [t.id]);
      t.commentCount = (countResult.first['cnt'] as int?) ?? 0;
    }
    return _threads;
  }

  Future<void> addThread(
      String communityId, String userId, String title, String content) async {
    final db = await _db.database;
    await db.insert('community_threads', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'communityId': communityId,
      'userId': userId,
      'title': title,
      'content': content,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<CommunityCommentModel>> getComments(String threadId) async {
    final db = await _db.database;
    final rows = await db.query('community_comments',
        where: 'threadId = ?',
        whereArgs: [threadId],
        orderBy: 'createdAt ASC');
    _comments = rows.map((r) => CommunityCommentModel.fromDb(r)).toList();
    return _comments;
  }

  Future<void> addComment(
      String threadId, String userId, String content) async {
    final db = await _db.database;
    await db.insert('community_comments', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'threadId': threadId,
      'userId': userId,
      'content': content,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }
}
