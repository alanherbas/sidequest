import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/utils/image_rules.dart';
import 'image_picker_service.dart';

/// Fotos privadas del progreso: copias duraderas, sin subirlas al catálogo público.
class ExperiencePhotoService {
  ExperiencePhotoService({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;
  final Future<Directory> Function() _directory;

  Future<List<String>> save(String uid, List<PickedImage> images) async {
    if (images.length > 5) throw ArgumentError('Máximo 5 fotografías.');
    if (images.isEmpty) return const [];
    final root = await _directory();
    final folder = Directory(
      p.join(root.path, 'experiences', base64Url.encode(utf8.encode(uid))),
    );
    await folder.create(recursive: true);
    final paths = <String>[];
    try {
      for (final image in images) {
        final extension = ImageRules.extension(image.bytes);
        final file = File(
          p.join(
            folder.path,
            '${DateTime.now().microsecondsSinceEpoch}_${paths.length}.$extension',
          ),
        );
        paths.add(file.path);
        await file.writeAsBytes(image.bytes, flush: true);
      }
      return paths;
    } catch (_) {
      await discard(paths);
      rethrow;
    }
  }

  Future<void> discard(List<String> paths) async {
    if (paths.isEmpty) return;
    final root = p.join((await _directory()).path, 'experiences');
    for (final name in paths) {
      if (!p.isWithin(root, name)) continue;
      final file = File(name);
      try {
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        /* Limpieza de copias temporales: no ocultar el error original. */
      }
    }
  }
}
