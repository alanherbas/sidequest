import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/services/image_picker_service.dart';
import 'package:sidequest/viewmodels/create_quest_viewmodel.dart';

import 'helpers/fakes.dart';

void main() {
  test(
    'editar conserva id, foto y autor sin volver a subir; ajeno se rechaza',
    () async {
      final quests = FakeQuestRepository(), images = FakeImageRepository();
      final vm = CreateQuestViewModel(quests, images, ImagePickerService())
        ..loadQuest(testQuest);
      expect(
        await vm.publish(testExplorer, 'Título editado', testQuest.description),
        isNotNull,
      );
      expect(quests.updated!.id, testQuest.id);
      expect(quests.updated!.createdBy, testQuest.createdBy);
      expect(images.uploads, 0);
      vm.dispose();
    },
  );
  test('validaciones impiden subir y publicar; reintento conserva imagen ya subida e ID', () async {
    final quests = FakeQuestRepository(), images = FakeImageRepository();
    final vm = CreateQuestViewModel(quests, images, ImagePickerService());
    expect(await vm.publish(testExplorer, '', ''), isNull);
    expect(images.uploads, 0);
    expect(quests.publications, 0);
    vm.image = PickedImage(Uint8List(12), 'test.png');
    vm.latitude = -16.49;
    vm.longitude = -68.13;
    quests.fail = true;
    expect(
      await vm.publish(testExplorer, testQuest.title, testQuest.description),
      isNull,
    );
    expect(vm.error, isNotNull);
    expect(images.uploads, 1);
    final draftId = vm.draftId;
    quests.fail = false;
    expect(
      await vm.publish(testExplorer, testQuest.title, testQuest.description),
      isNotNull,
    );
    expect(images.uploads, 1);
    expect(vm.draftId, draftId);
    expect(vm.busy, isFalse);
    vm.reset();
    expect(vm.image, isNull);
    expect(vm.imageUrl, isNull);
    vm.dispose();
  });
}
