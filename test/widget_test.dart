import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sidequest/app.dart';
import 'package:sidequest/services/image_picker_service.dart';
import 'package:sidequest/viewmodels/auth_viewmodel.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets(
    'rutas protegidas, validación, navegación y logout sin acceso por atrás',
    (tester) async {
      final auth = FakeAuthRepository();
      await tester.pumpWidget(
        SideQuestApp(
          auth: auth,
          quests: FakeQuestRepository(),
          progress: FakeProgressRepository(),
          images: FakeImageRepository(),
          picker: ImagePickerService(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('INICIAR AVENTURA'), findsOneWidget);
      await tester.ensureVisible(find.text('INICIAR AVENTURA'));
      await tester.tap(find.text('INICIAR AVENTURA'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe tu correo.'), findsOneWidget);
      expect(find.text('Escribe tu contraseña.'), findsOneWidget);
      auth.emit(testExplorer);
      await tester.pumpAndSettle();
      expect(find.text('Misiones de la comunidad'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.flag_outlined).last);
      await tester.pumpAndSettle();
      expect(find.text('Misiones'), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.person_outline).last);
      await tester.pumpAndSettle();
      expect(find.text(testExplorer.email), findsOneWidget);
      await tester.ensureVisible(find.text('Editar cuenta'));
      await tester.tap(find.text('Editar cuenta'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Nombre actualizado',
      );
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Nombre actualizado'), findsOneWidget);
      expect(auth.account!.username, 'Nombre actualizado');
      final ctx = tester.element(find.text(testExplorer.email));
      await ctx.read<AuthViewModel>().logout();
      await tester.pumpAndSettle();
      expect(find.text('INICIAR AVENTURA'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(testExplorer.email), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await auth.controller.close();
    },
  );
}
