import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../core/utils/app_error.dart';
import '../core/utils/image_rules.dart';

class CloudinaryService {
  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  // Son valores públicos de cliente; nunca usar un API secret aquí.
  static const cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'dvryoribw',
  );
  static const preset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'msjuvilj',
  );

  Future<String> upload(Uint8List bytes, String filename) async {
    final extension = ImageRules.extension(bytes);
    final request =
        http.MultipartRequest(
            'POST',
            Uri.https('api.cloudinary.com', '/v1_1/$cloudName/image/upload'),
          )
          ..fields['upload_preset'] = preset
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: 'sidequest.$extension',
            ),
          );
    final response = await _client
        .send(request)
        .timeout(const Duration(seconds: 45));
    final body = await response.stream.bytesToString().timeout(
      const Duration(seconds: 30),
    );
    if (response.statusCode != 200) {
      throw const AppException(
        'No se pudo subir la foto. Revisa la conexión o intenta con otra imagen.',
      );
    }
    final data = jsonDecode(body) as Map<String, dynamic>;
    final url = data['secure_url'] as String?;
    final parsed = Uri.tryParse(url ?? '');
    if (parsed == null ||
        parsed.scheme != 'https' ||
        parsed.host != 'res.cloudinary.com' ||
        data['resource_type'] != 'image') {
      throw const AppException('Cloudinary no devolvió una imagen válida.');
    }
    return url!;
  }

  void dispose() => _client.close();
}
