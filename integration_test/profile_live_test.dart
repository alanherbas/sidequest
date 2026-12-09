import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sidequest/firebase_options.dart';
import 'package:sidequest/repositories/firebase_repositories.dart';
import 'package:sidequest/services/firebase_auth_service.dart';
import 'package:sidequest/services/firestore_service.dart';
import 'package:sidequest/models/quest.dart';

// Opt-in: requiere la sesión existente del estudiante; no necesita su contraseña.
// Cambia temporalmente el nombre privado para verificar la escritura y lo restaura.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'perfil real: guardar nombre, recuperar y rechazar cambios no permitidos',
    (tester) async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final auth = FirebaseAuth.instance;
      final user = await auth.authStateChanges().first;
      expect(
        user,
        isNotNull,
        reason: 'Iniciar sesión antes de ejecutar esta prueba opt-in.',
      );
      final db = FirebaseFirestore.instance;
      final repository = FirebaseAuthRepository(
        FirebaseAuthService(auth),
        FirestoreService(db),
      );
      final original = await repository.recoverProfile();
      final ref = db.collection('users').doc(user!.uid);
      final before = (await ref.get(const GetOptions(source: Source.server)))
          .data()!;
      final temporary = original.username == 'Perfil QA temporal'
          ? 'Perfil QA alternativo'
          : 'Perfil QA temporal';
      try {
        final saved = await repository.updateProfile(temporary);
        expect(saved.username, temporary);
        final recovered = await repository.recoverProfile();
        expect(recovered.username, temporary);
        final after = (await ref.get(const GetOptions(source: Source.server)))
            .data()!;
        expect(after['uid'], before['uid']);
        expect(after['email'], before['email']);
        expect(after['createdAt'], before['createdAt']);
        for (final forbidden in <Map<String, dynamic>>[
          {'uid': 'otro-uid'},
          {'email': 'sin-verificar@example.invalid'},
          {'username': ''},
        ]) {
          await expectLater(
            ref.update(forbidden),
            throwsA(
              isA<FirebaseException>().having(
                (e) => e.code,
                'code',
                'permission-denied',
              ),
            ),
          );
        }
      } finally {
        await repository.updateProfile(original.username);
      }
      final questRepository = FirestoreQuestRepository(FirestoreService(db));
      final questId = 'crud-check-${DateTime.now().millisecondsSinceEpoch}';
      try {
        final created = await questRepository.publish(
          id: questId,
          title: 'Prueba temporal de edición',
          description:
              'Verificación técnica temporal de edición y borrado propio.',
          category: QuestCategory.exploration,
          imageUrl: 'https://res.cloudinary.com/dvryoribw/image/upload/v1796607248/taou6bhozci3lrrrzrkd.png',
          latitude: -16.49,
          longitude: -68.13,
          creator: original,
        );
        final changed = Quest(
          id: created.id,
          title: 'Edición confirmada',
          description: created.description,
          category: created.category,
          imageUrl: created.imageUrl,
          latitude: created.latitude,
          longitude: created.longitude,
          createdBy: created.createdBy,
          creatorName: created.creatorName,
          createdAt: created.createdAt,
        );
        final updated = await questRepository.update(changed);
        expect(updated.title, 'Edición confirmada');
        expect(updated.createdBy, created.createdBy);
        expect(updated.createdAt, created.createdAt);
        await expectLater(
          db.collection('quests').doc(questId).update({
            'createdBy': 'otro-uid',
          }),
          throwsA(
            isA<FirebaseException>().having(
              (e) => e.code,
              'code',
              'permission-denied',
            ),
          ),
        );
        await questRepository.delete(questId);
        expect(
          (await db
                  .collection('quests')
                  .doc(questId)
                  .get(const GetOptions(source: Source.server)))
              .exists,
          isFalse,
        );
      } finally {
        await questRepository.delete(questId);
      }
      final restored = await ref.get(const GetOptions(source: Source.server));
      expect(restored.data()?['username'], original.username);
      await File(
        '/data/user/0/com.alanherbas.sidequest/files/profile-result.json',
      ).writeAsString(
        jsonEncode({
          'profileNameUpdatedOnServer': true,
          'ownQuestEditedAndDeleted': true,
          'questOwnerImmutable': true,
          'profileRecovered': true,
          'uidEmailDatePreserved': true,
          'unverifiedEmailDenied': true,
          'uidChangeDenied': true,
          'invalidNameDenied': true,
          'originalNameRestored': true,
          'emailVerificationByUser': 'not-performed',
          'verifiedAt': DateTime.now().toUtc().toIso8601String(),
        }),
      );
    },
  );
}
