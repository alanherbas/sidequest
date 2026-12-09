import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sidequest/core/theme/app_theme.dart';
import 'package:sidequest/models/quest.dart';
import 'package:sidequest/widgets/quest_card.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('tarjeta muestra autor y contenido sin publicar correo privado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: QuestCard(
              quest: testQuest,
              status: QuestStatus.available,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text(testQuest.creatorName), findsOneWidget);
    expect(find.text(testQuest.title), findsOneWidget);
    expect(find.text(testExplorer.email), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
