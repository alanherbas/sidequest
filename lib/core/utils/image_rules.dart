import 'dart:typed_data';

import 'app_error.dart';

class ImageRules {
  static const maxBytes = 5 * 1024 * 1024;
  static String extension(Uint8List bytes) {
    if (bytes.length > maxBytes) {
      throw const AppException('La imagen debe pesar como máximo 5 MB.');
    }
    if (bytes.length < 12) {
      throw const AppException('La imagen no se puede leer.');
    }
    if (bytes[0] == 0xff && bytes[1] == 0xd8 && bytes[2] == 0xff) return 'jpg';
    if (bytes[0] == 137 &&
        bytes[1] == 80 &&
        bytes[2] == 78 &&
        bytes[3] == 71 &&
        bytes[4] == 13 &&
        bytes[5] == 10 &&
        bytes[6] == 26 &&
        bytes[7] == 10) {
      return 'png';
    }
    if (String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'webp';
    }
    throw const AppException('Elige una imagen JPG, PNG o WebP válida.');
  }
}
