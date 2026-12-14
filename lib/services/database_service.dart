import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService({DatabaseFactory? factory, this.databasePath})
    : _factory = factory ?? databaseFactory;
  final DatabaseFactory _factory;
  final String? databasePath;
  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();
  Future<Database> _open() async {
    try {
      final path =
          databasePath ??
          p.join(await _factory.getDatabasesPath(), 'sidequest_progress.db');
      return await _factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 2,
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 2) {
              await db.execute(
                'ALTER TABLE user_quests ADD COLUMN experience_text TEXT',
              );
              await db.execute(
                "ALTER TABLE user_quests ADD COLUMN experience_photos TEXT NOT NULL DEFAULT '[]'",
              );
            }
          },
          onCreate: (db, version) async {
            await db.execute('''
            CREATE TABLE user_quests (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              quest_id TEXT NOT NULL, user_id TEXT NOT NULL,
              title TEXT NOT NULL, description TEXT NOT NULL, category TEXT NOT NULL,
              image_url TEXT NOT NULL, latitude REAL NOT NULL, longitude REAL NOT NULL,
              created_by TEXT NOT NULL, creator_name TEXT NOT NULL, quest_created_at TEXT,
              status TEXT NOT NULL CHECK(status IN ('active', 'completed')),
              accepted_at INTEGER NOT NULL, completed_at INTEGER,
              experience_text TEXT, experience_photos TEXT NOT NULL DEFAULT '[]',
              UNIQUE(user_id, quest_id),
              CHECK((status = 'active' AND completed_at IS NULL) OR
                    (status = 'completed' AND completed_at IS NOT NULL))
            )
          ''');
            await db.execute(
              'CREATE INDEX user_quests_by_user ON user_quests(user_id, status)',
            );
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
  }
}
