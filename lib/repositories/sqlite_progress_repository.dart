import 'package:sqflite/sqflite.dart';

import '../models/quest.dart';
import '../services/database_service.dart';
import 'contracts.dart';

class SqliteProgressRepository implements ProgressRepository {
  SqliteProgressRepository(this.service);
  final DatabaseService service;
  @override
  Future<List<UserQuest>> list(String uid) async {
    final db = await service.database;
    final rows = await db.query(
      'user_quests',
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'accepted_at DESC, id DESC',
    );
    return rows
        .map(
          (r) => UserQuest(
            quest: Quest.fromMap(r['quest_id'] as String, {
              'title': r['title'],
              'description': r['description'],
              'category': r['category'],
              'imageUrl': r['image_url'],
              'latitude': r['latitude'],
              'longitude': r['longitude'],
              'createdBy': r['created_by'],
              'creatorName': r['creator_name'],
              'createdAt': r['quest_created_at'],
            }),
            userId: uid,
            status: r['status'] == 'completed'
                ? QuestStatus.completed
                : QuestStatus.active,
            acceptedAt: DateTime.fromMillisecondsSinceEpoch(
              r['accepted_at'] as int,
              isUtc: true,
            ),
            completedAt: r['completed_at'] == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    r['completed_at'] as int,
                    isUtc: true,
                  ),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> accept(String uid, Quest quest) async {
    if (uid.isEmpty) throw ArgumentError('Usuario requerido.');
    final db = await service.database;
    await db.insert('user_quests', {
      'user_id': uid,
      'quest_id': quest.id,
      'title': quest.title,
      'description': quest.description,
      'category': quest.category.name,
      'image_url': quest.imageUrl,
      'latitude': quest.latitude,
      'longitude': quest.longitude,
      'created_by': quest.createdBy,
      'creator_name': quest.creatorName,
      'quest_created_at': quest.createdAt?.toUtc().toIso8601String(),
      'status': 'active',
      'accepted_at': DateTime.now().toUtc().millisecondsSinceEpoch,
      'completed_at': null,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<bool> complete(String uid, String questId) async {
    final db = await service.database;
    final changed = await db.update(
      'user_quests',
      {
        'status': 'completed',
        'completed_at': DateTime.now().toUtc().millisecondsSinceEpoch,
      },
      where: 'user_id = ? AND quest_id = ? AND status = ?',
      whereArgs: [uid, questId, 'active'],
    );
    return changed == 1;
  }
}
