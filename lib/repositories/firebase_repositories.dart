import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/app_error.dart';
import '../models/explorer.dart';
import '../models/quest.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import 'contracts.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this.auth, this.store);
  final FirebaseAuthService auth;
  final FirestoreService store;
  @override
  Stream<Explorer?> get changes => auth.changes;
  @override
  Explorer? get current => auth.current;
  @override
  Future<void> login(String email, String password) =>
      auth.login(email, password);
  @override
  Future<void> register(String username, String email, String password) =>
      auth.register(username, email, password);
  @override
  Future<Explorer> recoverProfile() async {
    final user = current;
    if (user == null) {
      throw const AppException('Inicia sesión para recuperar tu perfil.');
    }
    return store.ensureProfile(user);
  }

  @override
  Future<void> logout() => auth.logout();

  @override
  Future<Explorer> updateProfile(String username) async {
    final user = current;
    if (user == null) throw const AppException('Vuelve a iniciar sesión.');
    await store.ensureProfile(user);
    // Firestore es la fuente del nombre del perfil, también al iniciar sesión.
    return store.updateProfile(user, username);
  }

  @override
  Future<void> requestEmailChange(String email, String password) =>
      auth.requestEmailChange(email, password);

  @override
  Future<Explorer> refreshAccount() async {
    await auth.reload();
    return recoverProfile();
  }
}

class FirestoreQuestRepository implements QuestRepository {
  FirestoreQuestRepository(this.store);
  final FirestoreService store;
  @override
  Stream<List<Quest>> watch() => store.watchQuests();
  @override
  Future<Quest?> find(String id) => store.findQuest(id);
  @override
  String newId() => store.quests.doc().id;
  @override
  Future<Quest> update(Quest quest) async {
    final ref = store.quests.doc(quest.id);
    final fields = quest.toMap()
      ..removeWhere(
        (key, _) =>
            ['id', 'createdBy', 'creatorName', 'createdAt'].contains(key),
      );
    await ref.update(fields).timeout(const Duration(seconds: 25));
    final saved = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    if (!saved.exists || saved.metadata.hasPendingWrites) {
      throw const AppException('No se pudo confirmar la edición.');
    }
    return store.decode(saved);
  }

  @override
  Future<void> delete(String id) async {
    final ref = store.quests.doc(id);
    final existing = await ref.get(const GetOptions(source: Source.server));
    if (!existing.exists) return;
    await ref.delete().timeout(const Duration(seconds: 25));
    if ((await ref.get(const GetOptions(source: Source.server))).exists) {
      throw const AppException('No se pudo confirmar el borrado.');
    }
  }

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
    final ref = store.quests.doc(id);
    final quest = Quest(
      id: id,
      title: title,
      description: description,
      category: category,
      imageUrl: imageUrl,
      latitude: latitude,
      longitude: longitude,
      createdBy: creator.uid,
      creatorName: creator.username,
    );
    final data = quest.toMap()..['createdAt'] = FieldValue.serverTimestamp();
    // set() no se resuelve hasta la confirmación del backend. En reintentos, usar el mismo ID.
    // Si el primer envío ya llegó, recuperar el documento en servidor antes de volver a escribir.
    final prior = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    if (prior.exists) {
      if (prior.data()?['createdBy'] != creator.uid) {
        throw const AppException('Identificador no disponible.');
      }
      return store.decode(prior);
    }
    await ref.set(data).timeout(const Duration(seconds: 35));
    final confirmed = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    if (!confirmed.exists || confirmed.metadata.hasPendingWrites) {
      throw const AppException(
        'La publicación todavía no está confirmada. Reintenta sin cambiar la foto.',
      );
    }
    return store.decode(confirmed);
  }
}
