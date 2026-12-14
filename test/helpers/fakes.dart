import 'dart:async';
import 'dart:typed_data';

import 'package:sidequest/models/explorer.dart';
import 'package:sidequest/models/quest.dart';
import 'package:sidequest/repositories/contracts.dart';

const testExplorer = Explorer(
  uid: 'test-a',
  username: 'Explorador de prueba',
  email: 'test@example.invalid',
);
const testQuest = Quest(
  id: 'quest-test',
  title: 'Misión de prueba',
  description: 'Objetivo válido de una prueba unitaria.',
  category: QuestCategory.nature,
  imageUrl: 'https://res.cloudinary.com/test/image/upload/fixture.png',
  latitude: -16.49,
  longitude: -68.13,
  createdBy: 'test-a',
  creatorName: 'Prueba',
);

class FakeAuthRepository implements AuthRepository {
  final controller = StreamController<Explorer?>.broadcast();
  Explorer? account;
  @override
  Explorer? get current => account;
  @override
  Stream<Explorer?> get changes async* {
    yield account;
    yield* controller.stream;
  }

  void emit(Explorer? value) {
    account = value;
    controller.add(value);
  }

  @override
  Future<void> login(String email, String password) async {
    emit(testExplorer);
  }

  @override
  Future<void> register(String username, String email, String password) async {
    emit(testExplorer);
  }

  @override
  Future<Explorer> recoverProfile() async => account!;
  bool failProfileSave = false;
  int profileSaves = 0;
  bool failEmailChange = false;
  String? requestedEmail;
  @override
  Future<void> requestEmailChange(String email, String password) async {
    if (failEmailChange) throw StateError('Fallo de verificación controlado');
    requestedEmail = email;
  }

  @override
  Future<Explorer> refreshAccount() async => account!;
  @override
  Future<Explorer> updateProfile(String username) async {
    profileSaves++;
    if (failProfileSave) throw StateError('Fallo controlado');
    final user = account!;
    return account = Explorer(
      uid: user.uid,
      username: username,
      email: user.email,
    );
  }

  @override
  Future<void> logout() async {
    emit(null);
  }
}

class FakeQuestRepository implements QuestRepository {
  Quest? updated;
  String? deleted;
  @override
  Future<Quest> update(Quest quest) async {
    updated = quest;
    return quest;
  }

  @override
  Future<void> delete(String id) async {
    deleted = id;
  }

  int publications = 0;
  bool fail = false;
  @override
  Stream<List<Quest>> watch() => Stream.value([]);
  @override
  Future<Quest?> find(String id) async => id == testQuest.id ? testQuest : null;
  @override
  String newId() => 'draft-test';
  @override
  Future<Quest> publish({
    required String id,
    required String title,
    required String description,
    required QuestCategory category,
    required String imageUrl,
    required double latitude,
    required double longitude,
    required Explorer creator,
  }) async {
    publications++;
    if (fail) throw StateError('Fallo unitario controlado');
    return testQuest;
  }
}

class FakeProgressRepository implements ProgressRepository {
  final Map<String, List<UserQuest>> records = {};
  @override
  Future<List<UserQuest>> list(String uid) async => records[uid] ?? [];
  @override
  Future<void> accept(String uid, Quest quest) async {
    final list = records.putIfAbsent(uid, () => []);
    if (!list.any((e) => e.quest.id == quest.id)) {
      list.add(
        UserQuest(
          quest: quest,
          userId: uid,
          status: QuestStatus.active,
          acceptedAt: DateTime.now(),
        ),
      );
    }
  }

  @override
  Future<bool> complete(
    String uid,
    String questId, {
    required String experience,
    List<String> photoPaths = const [],
  }) async {
    final list = records[uid] ?? [];
    final index = list.indexWhere(
      (e) => e.quest.id == questId && e.status == QuestStatus.active,
    );
    if (index < 0) return false;
    final old = list[index];
    list[index] = UserQuest(
      quest: old.quest,
      userId: uid,
      status: QuestStatus.completed,
      acceptedAt: old.acceptedAt,
      completedAt: DateTime.now(),
      experience: experience,
      photoPaths: photoPaths,
    );
    return true;
  }

  @override
  Future<bool> cancel(String uid, String questId) async {
    final list = records[uid] ?? [];
    final before = list.length;
    list.removeWhere(
      (e) => e.quest.id == questId && e.status == QuestStatus.active,
    );
    return before != list.length;
  }
}

class FakeImageRepository implements ImageRepository {
  int uploads = 0;
  @override
  Future<String> upload(Uint8List bytes, String filename) async {
    uploads++;
    return 'https://res.cloudinary.com/test/image/upload/fixture.png';
  }
}
