import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/explorer.dart';
import '../models/quest.dart';
import '../core/utils/app_error.dart';

class FirestoreService {
  FirestoreService(this.db);
  final FirebaseFirestore db;
  CollectionReference<Map<String, dynamic>> get quests =>
      db.collection('quests');
  Quest decode(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data()!);
    final timestamp = data['createdAt'];
    if (timestamp is Timestamp) data['createdAt'] = timestamp.toDate();
    return Quest.fromMap(doc.id, data);
  }

  Stream<List<Quest>> watchQuests() => quests
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(decode).toList(growable: false));
  Future<Quest?> findQuest(String id) async {
    final doc = await quests.doc(id).get();
    return doc.exists ? decode(doc) : null;
  }

  Future<Explorer> ensureProfile(Explorer user) async {
    final ref = db.collection('users').doc(user.uid);
    final profile = await ref.get().timeout(const Duration(seconds: 20));
    if (!profile.exists) {
      return db
          .runTransaction<Explorer>((transaction) async {
            final current = await transaction.get(ref);
            if (current.exists) {
              return Explorer(
                uid: user.uid,
                email: user.email,
                username:
                    current.data()?['username'] as String? ?? user.username,
              );
            }
            transaction.set(ref, {
              'uid': user.uid,
              'username': user.username,
              'email': user.email,
              'createdAt': FieldValue.serverTimestamp(),
            });
            return user;
          })
          .timeout(const Duration(seconds: 25));
    }
    // El correo solo se sincroniza después de verificarlo en Firebase Auth.
    if (profile.data()?['email'] != user.email && user.email.isNotEmpty) {
      await ref
          .update({'email': user.email})
          .timeout(const Duration(seconds: 25));
    }
    return Explorer(
      uid: user.uid,
      email: user.email,
      username: profile.data()?['username'] as String? ?? user.username,
    );
  }

  Future<Explorer> updateProfile(Explorer user, String username) async {
    final ref = db.collection('users').doc(user.uid);
    await ref
        .update({'username': username})
        .timeout(const Duration(seconds: 25));
    final saved = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    if (saved.metadata.hasPendingWrites ||
        saved.data()?['username'] != username) {
      throw const AppException(
        'No pudimos confirmar el cambio. Vuelve a intentar.',
      );
    }
    return Explorer(uid: user.uid, username: username, email: user.email);
  }
}
