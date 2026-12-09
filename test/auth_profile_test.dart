import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/models/explorer.dart';
import 'package:sidequest/viewmodels/auth_viewmodel.dart';

import 'helpers/fakes.dart';

Future<void> settleProfile() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  late FakeAuthRepository repository;
  late AuthViewModel vm;
  setUp(() async {
    repository = FakeAuthRepository()..account = testExplorer;
    vm = AuthViewModel(repository);
    await settleProfile();
  });
  tearDown(() async {
    vm.dispose();
    await repository.controller.close();
  });

  test(
    'guarda nombre conservando uid y correo; inválidos no escriben',
    () async {
      expect(await vm.updateProfile('a'), isFalse);
      expect(repository.profileSaves, 0);
      expect(await vm.updateProfile('  Nuevo explorador  '), isTrue);
      expect(vm.user!.username, 'Nuevo explorador');
      expect(vm.user!.uid, testExplorer.uid);
      expect(vm.user!.email, testExplorer.email);
      expect(repository.profileSaves, 1);
    },
  );

  test(
    'fallo al guardar mantiene el perfil anterior y permite reintentar',
    () async {
      repository.failProfileSave = true;
      expect(await vm.updateProfile('Otro nombre'), isFalse);
      expect(vm.user!.username, testExplorer.username);
      expect(vm.savingProfile, isFalse);
      expect(vm.profileSaveError, isNotNull);
      repository.failProfileSave = false;
      expect(await vm.updateProfile('Otro nombre'), isTrue);
    },
  );

  test(
    'correo exige contraseña y mantiene correo actual hasta verificación',
    () async {
      expect(
        await vm.updateProfile(
          testExplorer.username,
          email: 'nuevo@example.invalid',
        ),
        isFalse,
      );
      expect(repository.requestedEmail, isNull);
      expect(
        await vm.updateProfile(
          testExplorer.username,
          email: 'nuevo@example.invalid',
          password: 'solo-fixture-unitario',
        ),
        isTrue,
      );
      expect(repository.requestedEmail, 'nuevo@example.invalid');
      expect(vm.pendingEmail, 'nuevo@example.invalid');
      expect(vm.user!.email, testExplorer.email);
      repository.account = Explorer(
        uid: testExplorer.uid,
        username: testExplorer.username,
        email: 'nuevo@example.invalid',
      );
      await vm.refreshAccount();
      expect(vm.user!.email, 'nuevo@example.invalid');
      expect(vm.pendingEmail, isNull);
    },
  );

  test(
    'fallo de solicitud de correo distingue el nombre ya guardado',
    () async {
      repository.failEmailChange = true;
      expect(
        await vm.updateProfile(
          'Nuevo nombre',
          email: 'nuevo@example.invalid',
          password: 'solo-fixture-unitario',
        ),
        isFalse,
      );
      expect(vm.user!.username, 'Nuevo nombre');
      expect(vm.user!.email, testExplorer.email);
      expect(vm.profileSaveError, startsWith('El nombre se guardó.'));
    },
  );

  test(
    'una respuesta tardía no modifica otra cuenta ni duplica el envío',
    () async {
      final delayed = DelayedProfileRepository()..account = testExplorer;
      final otherVm = AuthViewModel(delayed);
      await settleProfile();
      final save = otherVm.updateProfile('Nombre anterior');
      expect(await otherVm.updateProfile('Doble envío'), isFalse);
      delayed.emit(
        const Explorer(
          uid: 'otra-cuenta',
          username: 'Otra cuenta',
          email: 'otra@example.invalid',
        ),
      );
      await settleProfile();
      delayed.saved.complete(
        const Explorer(
          uid: 'test-a',
          username: 'Nombre anterior',
          email: 'test@example.invalid',
        ),
      );
      expect(await save, isFalse);
      expect(otherVm.user!.uid, 'otra-cuenta');
      otherVm.dispose();
      await delayed.controller.close();
    },
  );
}

class DelayedProfileRepository extends FakeAuthRepository {
  final saved = Completer<Explorer>();
  @override
  Future<Explorer> updateProfile(String username) => saved.future;
}
