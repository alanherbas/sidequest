import 'dart:typed_data';

import '../models/explorer.dart';
import '../models/quest.dart';

abstract interface class AuthRepository {
  Stream<Explorer?> get changes;
  Explorer? get current;
  Future<void> login(String email, String password);
  Future<void> register(String username, String email, String password);
  Future<Explorer> recoverProfile();
  Future<Explorer> updateProfile(String username);
  Future<void> requestEmailChange(String email, String password);
  Future<Explorer> refreshAccount();
  Future<void> logout();
}

abstract interface class QuestRepository {
  Stream<List<Quest>> watch();
  Future<Quest?> find(String id);
  Future<Quest> publish({
    required String id,
    required String title,
    required String description,
    required QuestCategory category,
    required String imageUrl,
    required double latitude,
    required double longitude,
    required Explorer creator,
  });
  String newId();
  Future<Quest> update(Quest quest);
  Future<void> delete(String id);
}

abstract interface class ProgressRepository {
  Future<List<UserQuest>> list(String uid);
  Future<void> accept(String uid, Quest quest);
  Future<bool> complete(
    String uid,
    String questId, {
    required String experience,
    List<String> photoPaths = const [],
  });
  Future<bool> cancel(String uid, String questId);
}

abstract interface class ImageRepository {
  Future<String> upload(Uint8List bytes, String filename);
}
