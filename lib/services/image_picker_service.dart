import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../core/utils/image_rules.dart';

class PickedImage {
  const PickedImage(this.bytes, this.filename);
  final Uint8List bytes;
  final String filename;
}

class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;
  Future<PickedImage?> pick() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      imageQuality: 88,
    );
    return file == null ? null : _read(file);
  }

  Future<PickedImage?> recover() async {
    final lost = await _picker.retrieveLostData();
    if (lost.exception != null) throw lost.exception!;
    return lost.files?.isNotEmpty == true ? _read(lost.files!.first) : null;
  }

  Future<List<PickedImage>> pickMany({int limit = 5}) async {
    final files = await _picker.pickMultiImage(
      maxWidth: 2000,
      imageQuality: 88,
    );
    if (files.length > limit) {
      throw ArgumentError('Puedes adjuntar hasta $limit fotografías más.');
    }
    final images = <PickedImage>[];
    for (final file in files) {
      images.add(await _read(file));
    }
    return images;
  }

  Future<PickedImage> _read(XFile file) async {
    if (await file.length() > ImageRules.maxBytes) {
      // Validar antes de leer todo el archivo en memoria.
      ImageRules.extension(Uint8List(ImageRules.maxBytes + 1));
    }
    final bytes = await file.readAsBytes();
    ImageRules.extension(bytes);
    return PickedImage(bytes, file.name);
  }
}
