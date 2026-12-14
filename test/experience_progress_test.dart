import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sidequest/services/database_service.dart';
import 'package:sidequest/services/experience_photo_service.dart';
import 'package:sidequest/services/image_picker_service.dart';
import 'package:sidequest/repositories/sqlite_progress_repository.dart';
import 'package:sidequest/viewmodels/progress_viewmodel.dart';
import 'package:sidequest/models/quest.dart';

import 'helpers/fakes.dart';

void main() {
  sqfliteFfiInit();
  test('migración v1 conserva progreso; relato/fotos persisten; cancelar solo activas de la cuenta', () async {
    final dir = await Directory.systemTemp.createTemp('sidequest-upgrade-');
    final file = p.join(dir.path, 'progress.db');
    var service = DatabaseService(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    try {
      var repo = SqliteProgressRepository(service);
      await repo.accept('diego', testQuest);
      final db = await service.database;
      await repo.accept('legacy-completed', testQuest);
      await db.update(
        'user_quests',
        {'status': 'completed', 'completed_at': 123456},
        where: 'user_id = ?',
        whereArgs: ['legacy-completed'],
      );
      await db.execute('ALTER TABLE user_quests DROP COLUMN experience_text');
      await db.execute('ALTER TABLE user_quests DROP COLUMN experience_photos');
      await db.setVersion(1);
      await service.close();
      service = DatabaseService(
        factory: databaseFactoryFfi,
        databasePath: file,
      );
      repo = SqliteProgressRepository(service);
      final legacy = (await repo.list('legacy-completed')).single;
      expect(legacy.status, QuestStatus.completed);
      expect(legacy.experience, isNull);
      expect(legacy.photoPaths, isEmpty);
      expect((await repo.list('diego')).single.status, QuestStatus.active);
      expect(await repo.cancel('maria', testQuest.id), false);
      expect(await repo.cancel('diego', testQuest.id), true);
      expect(await repo.list('diego'), isEmpty);
      await repo.accept('diego', testQuest);
      await expectLater(
        repo.complete('diego', testQuest.id, experience: '  '),
        throwsArgumentError,
      );
      expect(
        await repo.complete(
          'diego',
          testQuest.id,
          experience: '  Una experiencia guardada.  ',
          photoPaths: ['foto1.jpg', 'foto2.jpg'],
        ),
        true,
      );
      expect(await repo.cancel('diego', testQuest.id), false);
      expect(
        await repo.complete('diego', testQuest.id, experience: 'No reemplazar'),
        false,
      );
      await service.close();
      service = DatabaseService(
        factory: databaseFactoryFfi,
        databasePath: file,
      );
      repo = SqliteProgressRepository(service);
      final saved = (await repo.list('diego')).single;
      expect(saved.experience, 'Una experiencia guardada.');
      expect(saved.photoPaths, ['foto1.jpg', 'foto2.jpg']);
      expect(await repo.list('maria'), isEmpty);
    } finally {
      await service.close();
      await dir.delete(recursive: true);
    }
  });

  test(
    'fotos privadas son copias duraderas y la limpieza respeta el directorio',
    () async {
      final dir = await Directory.systemTemp.createTemp('sidequest-photo-');
      final service = ExperiencePhotoService(directory: () async => dir);
      try {
        final image = PickedImage(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a2ioAAAAASUVORK5CYII=',
          ),
          'evidencia.png',
        );
        final files = await service.save('../otra-cuenta', [image, image]);
        expect(files, hasLength(2));
        expect(files.every((file) => p.isWithin(dir.path, file)), true);
        expect(await File(files.first).readAsBytes(), image.bytes);
        final unrelated = File(p.join(dir.path, 'conservar.txt'));
        await unrelated.writeAsString('conservar');
        await service.discard([...files, unrelated.path]);
        expect(await File(files.first).exists(), false);
        expect(await unrelated.exists(), true);
      } finally {
        await dir.delete(recursive: true);
      }
    },
  );

  test('ViewModel exige experiencia, evita finalización por act y no mezcla cuentas', () async {
    final repo = FakeProgressRepository();
    final vm = ProgressViewModel(repo);
    vm.bind('diego');
    await vm.refresh();
    expect(await vm.act(testQuest), true);
    expect(await vm.act(testQuest), false);
    expect(await vm.finish(testQuest, ' ', []), false);
    expect(await vm.cancel(testQuest), true);
    expect(vm.status(testQuest.id), QuestStatus.available);
    await vm.act(testQuest);
    expect(
      await vm.finish(testQuest, 'Mi experiencia real de la misión.', []),
      true,
    );
    vm.bind('maria');
    await vm.refresh();
    expect(vm.entries, isEmpty);
    vm.bind('diego');
    await vm.refresh();
    expect(
      vm.entry(testQuest.id)!.experience,
      'Mi experiencia real de la misión.',
    );
    vm.dispose();
  });
}
