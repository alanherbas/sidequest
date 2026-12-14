// Prueba opt-in: lectura remota únicamente; progreso y experiencias en SQLite temporal.
// No ejecutar mvp_live_test.dart para esta ampliación: publica datos técnicos.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sidequest/app.dart';
import 'package:sidequest/firebase_options.dart';
import 'package:sidequest/repositories/firebase_repositories.dart';
import 'package:sidequest/repositories/sqlite_progress_repository.dart';
import 'package:sidequest/services/database_service.dart';
import 'package:sidequest/services/firebase_auth_service.dart';
import 'package:sidequest/services/firestore_service.dart';
import 'package:sidequest/services/image_picker_service.dart';
import 'package:sidequest/services/experience_photo_service.dart';
import 'package:sidequest/viewmodels/progress_viewmodel.dart';
import 'package:sidequest/models/quest.dart';

import '../test/helpers/fakes.dart' show FakeImageRepository;

class EvidencePicker extends ImagePickerService {
  EvidencePicker(this.image);
  final PickedImage image;
  @override
  Future<List<PickedImage>> pickMany({int limit = 5}) async => [image, image];
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'ampliación Android sin escribir en Firestore y sin progreso de prueba residual',
    (tester) async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final user = FirebaseAuth.instance.currentUser;
      expect(
        user,
        isNotNull,
        reason: 'Inicia sesión personalmente antes de ejecutar esta prueba.',
      );
      final uid = user!.uid;
      final store = FirestoreService(FirebaseFirestore.instance);
      final quests = FirestoreQuestRepository(store);
      final existing = await FirebaseFirestore.instance
          .collection('quests')
          .get(const GetOptions(source: Source.server));
      expect(existing.docs, isNotEmpty);
      final quest = await quests.find(existing.docs.first.id);
      expect(quest, isNotNull);
      final photo = await http.get(Uri.parse(quest!.imageUrl));
      expect(photo.statusCode, 200);
      final temp = await Directory.systemTemp.createTemp(
        'sidequest-upgrade-isolated-',
      );
      final database = DatabaseService(
        databasePath: '${temp.path}/progress.db',
      );
      final repo = SqliteProgressRepository(database);
      final localPhotos = ExperiencePhotoService(directory: () async => temp);
      var paths = <String>[];
      Future<void> until(bool Function() ready, {int seconds = 25}) async {
        for (var i = 0; i < seconds * 4; i++) {
          if (ready()) return;
          await tester.pump(const Duration(milliseconds: 250));
        }
        fail('Tiempo agotado esperando la interfaz');
      }

      Future<void> shot(String name) async {
        await tester.pump(const Duration(milliseconds: 400));
        await binding.takeScreenshot(name);
      }

      try {
        await tester.pumpWidget(
          SideQuestApp(
            auth: FirebaseAuthRepository(
              FirebaseAuthService(FirebaseAuth.instance),
              store,
            ),
            quests: quests,
            progress: repo,
            experiencePhotos: localPhotos,
            images: FakeImageRepository(),
            picker: EvidencePicker(
              PickedImage(photo.bodyBytes, 'referencia.jpg'),
            ),
          ),
        );
        await until(
          () => find.text('Misiones de la comunidad').evaluate().isNotEmpty,
        );
        await binding.convertFlutterSurfaceToImage();
        await shot('upgrade_01_explorar');
        final context = tester.element(find.text('Misiones de la comunidad'));
        final progress = context.read<ProgressViewModel>();
        final router = GoRouterAccess.of(context);
        router('/quest/${quest.id}');
        await tester.pump();
        await until(() => find.text('ACEPTAR MISIÓN').evaluate().isNotEmpty);
        await tester.ensureVisible(find.text('ACEPTAR MISIÓN'));
        await tester.pump();
        await tester.tap(find.text('ACEPTAR MISIÓN'));
        await tester.pump();
        await until(() => progress.status(quest.id) == QuestStatus.active);
        await tester.ensureVisible(find.text('CANCELAR MISIÓN'));
        await tester.pump();
        await shot('upgrade_02_cancelar');
        await tester.tap(find.text('CANCELAR MISIÓN'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CANCELAR MISIÓN').last);
        await tester.pumpAndSettle();
        expect(progress.status(quest.id), QuestStatus.available);
        await tester.ensureVisible(find.text('ACEPTAR MISIÓN'));
        await tester.tap(find.text('ACEPTAR MISIÓN'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
        await tester.tap(find.text('COMPLETAR MISIÓN'));
        await tester.pumpAndSettle();
        await shot('upgrade_03_formulario');
        await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
        await tester.tap(find.text('COMPLETAR MISIÓN'));
        await tester.pumpAndSettle();
        expect(
          find.text('Escribe tu experiencia para completar la misión.'),
          findsOneWidget,
        );
        await tester.enterText(
          find.byType(TextFormField),
          'Prueba aislada del registro: el relato y las fotografías se conservan en el dispositivo.',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.ensureVisible(find.text('ADJUNTAR FOTOGRAFÍAS'));
        await tester.tap(find.text('ADJUNTAR FOTOGRAFÍAS'));
        await tester.pumpAndSettle();
        expect(find.text('Quitar foto 2'), findsOneWidget);
        await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
        await tester.tap(find.text('COMPLETAR MISIÓN'));
        await tester.pumpAndSettle();
        await shot('upgrade_04_confirmacion');
        await tester.tap(find.text('VOLVER').last);
        await tester.pumpAndSettle();
        expect(progress.status(quest.id), QuestStatus.active);
        await tester.tap(find.text('COMPLETAR MISIÓN'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SÍ, COMPLETAR'));
        await tester.pump();
        await until(() => progress.status(quest.id) == QuestStatus.completed);
        paths = progress.entry(quest.id)!.photoPaths;
        expect(paths, hasLength(2));
        await until(() => find.text('SEGUIR EXPLORANDO').evaluate().isNotEmpty);
        await tester.tap(find.text('SEGUIR EXPLORANDO'));
        await tester.pumpAndSettle();
        router('/experience/${quest.id}');
        await tester.pumpAndSettle();
        await shot('upgrade_05_experiencia');
        expect(find.byType(Image), findsNWidgets(2));
        await database.close();
        final stored = await repo.list(uid);
        expect(stored.single.photoPaths, hasLength(2));
        expect(stored.single.experience, contains('Prueba aislada'));
        router('/map');
        await tester.pump();
        await until(() => find.byTooltip('Mi ubicación').evaluate().isNotEmpty);
        await tester.pump(const Duration(seconds: 14));
        expect(
          find.byTooltip('Tu ubicación'),
          findsOneWidget,
          reason: 'Se requiere ubicación del emulador configurada y permiso concedido.',
        );
        await shot('upgrade_06_mapa');
        await tester.enterText(
          find.byType(TextField).first,
          'Cochabamba Bolivia',
        );
        await tester.tap(find.byTooltip('Buscar lugar'));
        await tester.pump();
        await until(() => find.byType(ListTile).evaluate().isNotEmpty);
        await shot('upgrade_07_busqueda');
        await tester.tap(find.byType(ListTile).first);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Mi ubicación'));
        await tester.pump(const Duration(seconds: 14));
        await shot('upgrade_08_ubicacion');
        binding.reportData = {
          ...?binding.reportData,
          'readOnlyFirestore': true,
          'isolatedSqlite': true,
          'photos': 2,
          'cancelledAndCompleted': true,
          'searchResults': true,
        };
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await database.close();
        await localPhotos.discard(paths);
        await temp.delete(recursive: true);
      }
    },
  );
}

// Mantiene la navegación del test en las mismas rutas públicas que usa la app.
class GoRouterAccess {
  static void Function(String) of(BuildContext context) =>
      (path) => GoRouter.of(context).push(path);
}
