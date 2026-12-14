import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sidequest/main.dart' as app;
import 'package:sidequest/firebase_options.dart';
import 'package:sidequest/models/quest.dart';
import 'package:sidequest/repositories/sqlite_progress_repository.dart';
import 'package:sidequest/services/image_picker_service.dart';
import 'package:sidequest/viewmodels/auth_viewmodel.dart';
import 'package:sidequest/viewmodels/create_quest_viewmodel.dart';
import 'package:sidequest/viewmodels/progress_viewmodel.dart';

// Prueba opt-in de servicios reales. Requiere sesión creada por el estudiante
// en este mismo applicationId y una imagen autorizada en almacenamiento interno.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.shouldPropagateDevicePointerEvents = true;
  testWidgets(
    'Recorrido Android real: publicar, mapa, aceptar, completar y recuperar SQLite',
    (tester) async {
      Future<void> until(bool Function() condition, {int seconds = 90}) async {
        final deadline = DateTime.now().add(Duration(seconds: seconds));
        while (!condition()) {
          if (DateTime.now().isAfter(deadline)) {
            fail(
              'No se alcanzó el estado esperado dentro de $seconds segundos.',
            );
          }
          await tester.pump(const Duration(milliseconds: 300));
        }
        await tester.pump(const Duration(milliseconds: 500));
      }

      Future<void> screenshot(String name) async {
        await tester.pump(const Duration(seconds: 2));
        await binding.takeScreenshot(name);
      }

      GoRouter router() => GoRouter.of(
        tester.element(find.byType(NavigationBar, skipOffstage: false).first),
      );

      await app.main();
      await tester.pump();
      final hadSessionOnStart = FirebaseAuth.instance.currentUser != null;
      await until(
        () => find.text('Misiones de la comunidad').evaluate().isNotEmpty,
        seconds: 300,
      );
      final account = FirebaseAuth.instance.currentUser;
      expect(
        account,
        isNotNull,
        reason:
            'El estudiante debe crear/iniciar su cuenta desde la app primero.',
      );
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(account!.uid)
          .get(const GetOptions(source: Source.server));
      expect(profile.exists, isTrue);
      expect(profile.data()?['uid'], account.uid);
      final negativeApp = await Firebase.initializeApp(
        name: 'sidequest-negative-auth',
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final negativeAuth = FirebaseAuth.instanceFor(app: negativeApp);
      try {
        await expectLater(
          negativeAuth.signInWithEmailAndPassword(
            email: account.email!,
            password: 'incorrecta-${DateTime.now().microsecondsSinceEpoch}',
          ),
          throwsA(
            isA<FirebaseAuthException>().having(
              (e) => e.code,
              'code',
              anyOf('invalid-credential', 'wrong-password'),
            ),
          ),
        );
        expect(negativeAuth.currentUser, isNull);
      } finally {
        await negativeApp.delete();
      }
      await expectLater(
        FirebaseFirestore.instance
            .collection('users')
            .doc('otra-cuenta-no-autorizada')
            .get(const GetOptions(source: Source.server)),
        throwsA(
          isA<FirebaseException>().having(
            (e) => e.code,
            'code',
            'permission-denied',
          ),
        ),
      );
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
      await screenshot('02_tablero_inicial');

      final scope = tester.element(find.byType(NavigationBar).first);
      final auth = scope.read<AuthViewModel>();
      final progress = scope.read<ProgressViewModel>();
      final create = scope.read<CreateQuestViewModel>();
      final id =
          'verificacion-${DateTime.now().toUtc().millisecondsSinceEpoch}';
      final title = 'Prueba técnica SideQuest ${id.substring(id.length - 6)}';
      const description =
          'Misión de prueba técnica para verificar publicación, mapa y progreso. La imagen es una captura de la aplicación, no una fotografía de este lugar. Finalización manual.';
      final image = File(
        '/data/user/0/com.alanherbas.sidequest/files/sidequest-probe.png',
      );
      expect(
        await image.exists(),
        isTrue,
        reason: 'Copiar captura técnica autorizada al directorio interno de la app.',
      );
      router().go('/create');
      await tester.pump(const Duration(seconds: 1));
      create.image = PickedImage(
        await image.readAsBytes(),
        'sidequest-probe.png',
      );
      create.draftId = id;
      create.chooseLocation(-16.4897, -68.1193);
      create.draftId = id;
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).at(0), title);
      await tester.enterText(find.byType(TextFormField).at(1), description);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.ensureVisible(find.text('PUBLICAR MISIÓN'));
      await screenshot('05_formulario_real');
      await tester.tap(find.text('PUBLICAR MISIÓN'));
      await tester.pump();
      await until(
        () => find.text('PANEL DE MISIÓN').evaluate().isNotEmpty,
        seconds: 130,
      );
      final document = await FirebaseFirestore.instance
          .collection('quests')
          .doc(id)
          .get(const GetOptions(source: Source.server));
      expect(document.exists, isTrue);
      expect(document.metadata.hasPendingWrites, isFalse);
      expect(document.data()?['createdBy'], account.uid);
      expect(document.data()?['latitude'], -16.4897);
      expect(
        document.data()?['imageUrl'],
        startsWith('https://res.cloudinary.com/dvryoribw/'),
      );
      await screenshot('06_detalle_publicado');
      await expectLater(
        FirebaseFirestore.instance.collection('quests').doc(id).update({
          'createdBy': 'Cambio prohibido de propietario',
        }),
        throwsA(
          isA<FirebaseException>().having(
            (e) => e.code,
            'code',
            'permission-denied',
          ),
        ),
      );

      await tester.ensureVisible(find.text('VER UBICACIÓN'));
      await tester.tap(find.text('VER UBICACIÓN'));
      await tester.pump();
      await until(
        () => find.text('© OpenStreetMap contributors').evaluate().isNotEmpty,
      );
      await tester.pump(const Duration(seconds: 8));
      await screenshot('04_mapa_atribucion');
      await tester.tap(find.byTooltip(title).first);
      await tester.pump();
      await tester.tap(find.byType(ListTile).last);
      await tester.pump();
      await until(() => find.text('ACEPTAR MISIÓN').evaluate().isNotEmpty);
      await tester.ensureVisible(find.text('ACEPTAR MISIÓN'));
      await tester.tap(find.text('ACEPTAR MISIÓN'));
      await tester.pump();
      await until(() => progress.status(id) == QuestStatus.active);
      await screenshot('07_mision_activa');
      await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
      await tester.tap(find.text('COMPLETAR MISIÓN'));
      await tester.pump();
      await until(
        () => find.text('Registrar mi experiencia').evaluate().isNotEmpty,
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'Experiencia de la prueba de integración opt-in.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
      await tester.tap(find.text('COMPLETAR MISIÓN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SÍ, COMPLETAR'));
      await tester.pump();
      await until(
        () => find.text('¡MISIÓN\nCOMPLETADA!').evaluate().isNotEmpty,
      );
      await screenshot('08_mision_completada');
      await tester.tap(find.text('SEGUIR EXPLORANDO'));
      await tester.pump();
      final repository = progress.repository as SqliteProgressRepository;
      expect(
        await repository.complete(
          account.uid,
          id,
          experience: 'Repetición controlada',
        ),
        isFalse,
      );
      final before = (await repository.list(account.uid))
          .singleWhere((e) => e.quest.id == id);
      expect(before.status, QuestStatus.completed);
      expect(await repository.list('${account.uid}-otra'), isEmpty);
      await repository.service.close();
      final after = (await repository.list(account.uid))
          .singleWhere((e) => e.quest.id == id);
      expect(after.completedAt, before.completedAt);
      await progress.refresh();
      router().go('/log');
      await until(() => find.textContaining('Hechas (').evaluate().isNotEmpty);
      await tester.tap(find.textContaining('Hechas ('));
      await tester.pump();
      await screenshot('09_questlog_sqlite_reabierto');
      expect(auth.user?.uid, account.uid);
      await File('/data/user/0/com.alanherbas.sidequest/files/live-result.json')
          .writeAsString(
            jsonEncode({
              'questId': id,
              'title': title,
              'completedAt': after.completedAt?.toUtc().toIso8601String(),
              'firestoreConfirmed': true,
              'profileConfirmed': true,
              'loginWithExistingAccount': !hadSessionOnStart,
              'foreignProfileDenied': true,
              'questUpdateDenied': true,
              'incorrectPasswordDenied': true,
              'sqliteReopened': true,
            }),
          );
      stdout.writeln(
        'Recorrido real Android completado. Documento de prueba: $id. Sin credenciales en salida.',
      );
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_MVP'),
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
