// lib/features/camera/data/models/captured_photo_model.dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/captured_photo_entity.dart';

class CapturedPhotoModel extends CapturedPhotoEntity {
  const CapturedPhotoModel({
    required super.localPath,
    required super.fileSizeBytes,
    required super.capturedAt,
    required super.source,
    super.productId,
  });

  factory CapturedPhotoModel.fromXFile(
    XFile file, {
    required PhotoSource source,
  }) {
    final fileObj = File(file.path);
    return CapturedPhotoModel(
      localPath: file.path,
      fileSizeBytes: fileObj.existsSync() ? fileObj.lengthSync() : 0,
      capturedAt: DateTime.now(),
      source: source,
    );
  }
}
