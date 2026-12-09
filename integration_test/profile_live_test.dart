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
      final restored = await ref.get(const GetOptions(source: Source.server));
      expect(restored.data()?['username'], original.username);
      await File(
        '/data/user/0/com.alanherbas.sidequest/files/profile-result.json',
      ).writeAsString(
        jsonEncode({
          'profileNameUpdatedOnServer': true,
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
