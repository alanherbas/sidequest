import 'dart:typed_data';

import '../services/cloudinary_service.dart';
import 'contracts.dart';

class CloudinaryImageRepository implements ImageRepository {
  CloudinaryImageRepository(this.service);
  final CloudinaryService service;
  @override
  Future<String> upload(Uint8List bytes, String filename) =>
      service.upload(bytes, filename);
}
