import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

/// Handles private, compressed local tenant profile photos (never ID scans).
class TenantPhotoService {
  TenantPhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  static const Uuid _uuid = Uuid();

  /// Requests camera permission only when the owner chooses Camera, then picks & compresses.
  Future<String?> pickAndCompressPhoto({
    required ImageSource source,
  }) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        return null;
      }
    }

    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked == null) return null;

    final docsDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(docsDir.path, 'tenant_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    final targetPath = p.join(photosDir.path, '${_uuid.v4()}.jpg');
    final compressed = await FlutterImageCompress.compressAndGetFile(
      picked.path,
      targetPath,
      minWidth: 600,
      minHeight: 600,
      quality: 75,
      format: CompressFormat.jpeg,
    );

    if (compressed != null) {
      return compressed.path;
    }

    // Fallback copy if platform compressor returns null.
    final copied = await File(picked.path).copy(targetPath);
    return copied.path;
  }

  Future<void> deletePhotoFileIfExists(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
