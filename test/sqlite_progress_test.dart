import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sidequest/services/database_service.dart';
import 'package:sidequest/repositories/sqlite_progress_repository.dart';
import 'package:sidequest/models/quest.dart';

import 'helpers/fakes.dart';

void main() {
  sqfliteFfiInit();
  test('SQLite real: unicidad, finalización idempotente, reapertura y aislamiento de cuentas', () async {
    final directory = await Directory.systemTemp.createTemp(
      'sidequest-sqlite-test-',
    );
    final dbPath = path.join(directory.path, 'progress.db');
    var service = DatabaseService(
      factory: databaseFactoryFfi,
      databasePath: dbPath,
    );
    try {
      var repository = SqliteProgressRepository(service);
      await repository.accept('account-a', testQuest);
      await repository.accept('account-a', testQuest);
      expect(await repository.list('account-a'), hasLength(1));
      expect(
        (await repository.list('account-a')).single.status,
        QuestStatus.active,
      );
      expect(await repository.list('account-b'), isEmpty);
      expect(
        await repository.complete(
          'account-b',
          testQuest.id,
          experience: 'Relato de prueba',
        ),
        isFalse,
      );
      expect(
        await repository.complete(
          'account-a',
          testQuest.id,
          experience: 'Relato de prueba',
        ),
        isTrue,
      );
      final completedAt = (await repository.list('account-a'))
          .single
          .completedAt;
      expect(completedAt, isNotNull);
      expect(
        await repository.complete(
          'account-a',
          testQuest.id,
          experience: 'Otro relato',
        ),
        isFalse,
      );
      await repository.accept('account-a', testQuest);
      expect(
        (await repository.list('account-a')).single.completedAt,
        completedAt,
      );
      await service.close();
      service = DatabaseService(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      repository = SqliteProgressRepository(service);
      final reopened = await repository.list('account-a');
      expect(reopened.single.status, QuestStatus.completed);
      expect(reopened.single.quest.description, testQuest.description);
      expect(reopened.single.completedAt, completedAt);
      await repository.accept('account-b', testQuest);
      expect(
        (await repository.list('account-b')).single.status,
        QuestStatus.active,
      );
      expect(
        (await repository.list('account-a')).single.status,
        QuestStatus.completed,
      );
    } finally {
      await service.close();
      await directory.delete(recursive: true);
    }
  });
}
