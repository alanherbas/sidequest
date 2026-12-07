import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/core/utils/app_error.dart';
import 'package:sidequest/core/utils/image_rules.dart';
import 'package:sidequest/core/utils/validators.dart';
import 'package:sidequest/models/quest.dart';

void main() {
  test('correo, contraseña y campos de misión rechazan entradas inválidas', () {
    expect(Validators.email('sin-arroba'), isNotNull);
    expect(Validators.email('alguien@example.invalid'), isNull);
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('12345678'), isNull);
    expect(Validators.title('   '), isNotNull);
    expect(Validators.title('Misión válida'), isNull);
    expect(Validators.description('breve'), isNotNull);
  });
  test('coordenadas finitas y rangos válidos', () {
    expect(Validators.coordinates(-16.49, -68.13), isTrue);
    expect(Validators.coordinates(double.nan, 0), isFalse);
    expect(Validators.coordinates(91, 0), isFalse);
    expect(Validators.coordinates(0, 181), isFalse);
    expect(Validators.coordinates(null, null), isFalse);
  });
  test(
    'imagen válida por firma y rechazo de contenido/tamaño no permitido',
    () {
      expect(
        ImageRules.extension(
          Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 0]),
        ),
        'png',
      );
      expect(
        () => ImageRules.extension(Uint8List(20)),
        throwsA(isA<AppException>()),
      );
      expect(
        () => ImageRules.extension(Uint8List(ImageRules.maxBytes + 1)),
        throwsA(isA<AppException>()),
      );
    },
  );
  test('modelo conserva coordenadas y tolera fecha de servidor pendiente', () {
    final data = {
      'title': 'Una misión',
      'latitude': -16,
      'longitude': -68.5,
      'category': 'nature',
    };
    final quest = Quest.fromMap('abc', data);
    expect(quest.createdAt, isNull);
    expect(quest.category, QuestCategory.nature);
    expect(Quest.fromMap(quest.id, quest.toMap()).latitude, -16);
    expect(
      () => Quest.fromMap('x', {...data, 'latitude': double.infinity}),
      throwsFormatException,
    );
  });
}
