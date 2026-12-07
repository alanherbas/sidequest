import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/services/cloudinary_service.dart';

// Opt-in: prueba de red real. Usa una imagen propia/autorizada indicada por ruta.
// No se ejecuta en la suite normal ni requiere credenciales administrativas.
void main() {
  test(
    'Cloudinary real: subir imagen autorizada y recuperar URL HTTPS',
    () async {
      final imagePath = Platform.environment['SIDEQUEST_TEST_IMAGE'];
      expect(
        imagePath,
        isNotNull,
        reason: 'Indicar SIDEQUEST_TEST_IMAGE con ruta local autorizada.',
      );
      final service = CloudinaryService();
      final client = http.Client();
      try {
        final url = await service.upload(
          await File(imagePath!).readAsBytes(),
          'sidequest-service-probe.png',
        );
        final response = await client
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 30));
        expect(response.statusCode, 200);
        expect(response.headers['content-type'], startsWith('image/'));
        expect(response.bodyBytes, isNotEmpty);
        stdout.writeln(
          'Cloudinary real: subida y descarga HTTP 200. URL: $url',
        );
        final evidencePath = Platform.environment['SIDEQUEST_TEST_RESULT'];
        if (evidencePath != null) {
          await File(evidencePath).writeAsString(
            'Fecha UTC: ${DateTime.now().toUtc().toIso8601String()}\n'
            'Subida HTTPS real con preset público; descarga HTTP 200.\n'
            'Imagen de prueba técnica, no demuestra publicación Firestore ni fotografía de un lugar.\n$url\n',
          );
        }
      } finally {
        service.dispose();
        client.close();
      }
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_CLOUDINARY'),
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
