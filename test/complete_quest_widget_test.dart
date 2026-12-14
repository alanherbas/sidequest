import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sidequest/services/image_picker_service.dart';
import 'package:sidequest/viewmodels/progress_viewmodel.dart';
import 'package:sidequest/viewmodels/quest_viewmodel.dart';
import 'package:sidequest/views/quests/complete_quest_view.dart';
import 'package:sidequest/views/quests/detail_view.dart';
import 'package:sidequest/models/quest.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets(
    'el formulario exige relato y permite volver del modal sin completar',
    (tester) async {
      final repo = FakeProgressRepository();
      await repo.accept('diego', testQuest);
      final vm = ProgressViewModel(repo);
      vm.bind('diego');
      await vm.refresh();
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, state) => Scaffold(
              body: TextButton(
                onPressed: () => state.extra,
                child: const Text('Inicio'),
              ),
            ),
            routes: [
              GoRoute(
                path: 'complete',
                builder: (_, state) =>
                    const CompleteQuestView(questId: 'quest-test'),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: vm),
            Provider(create: (_) => ImagePickerService()),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      router.push('/complete');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
      await tester.tap(find.text('COMPLETAR MISIÓN'));
      await tester.pumpAndSettle();
      expect(
        find.text('Escribe tu experiencia para completar la misión.'),
        findsOneWidget,
      );
      expect(vm.status(testQuest.id), QuestStatus.active);
      await tester.enterText(
        find.byType(TextFormField),
        'Una experiencia que quiero conservar.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.ensureVisible(find.text('COMPLETAR MISIÓN'));
      await tester.tap(find.text('COMPLETAR MISIÓN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('VOLVER').last);
      await tester.pumpAndSettle();
      expect(vm.status(testQuest.id), QuestStatus.active);
      await tester.tap(find.text('COMPLETAR MISIÓN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SÍ, COMPLETAR'));
      await tester.pumpAndSettle();
      expect(vm.status(testQuest.id), QuestStatus.completed);
      expect(
        vm.entry(testQuest.id)!.experience,
        'Una experiencia que quiero conservar.',
      );
      expect(vm.entry(testQuest.id)!.photoPaths, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      vm.dispose();
    },
  );

  testWidgets(
    'cancelar desde detalle pide confirmación y no borra la publicación',
    (tester) async {
      final repo = FakeProgressRepository();
      await repo.accept('diego', testQuest);
      final vm = ProgressViewModel(repo);
      vm.bind('diego');
      await vm.refresh();
      final quests = FakeQuestRepository();
      final board = QuestViewModel(quests);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: vm),
            ChangeNotifierProvider.value(value: board),
          ],
          child: const MaterialApp(home: DetailView(questId: 'quest-test')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('CANCELAR MISIÓN'));
      await tester.drag(find.byType(ListView), const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCELAR MISIÓN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('VOLVER'));
      await tester.pumpAndSettle();
      expect(vm.status(testQuest.id), QuestStatus.active);
      await tester.tap(find.text('CANCELAR MISIÓN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCELAR MISIÓN').last);
      await tester.pumpAndSettle();
      expect(vm.status(testQuest.id), QuestStatus.available);
      expect(quests.deleted, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      board.dispose();
      vm.dispose();
    },
  );
}
