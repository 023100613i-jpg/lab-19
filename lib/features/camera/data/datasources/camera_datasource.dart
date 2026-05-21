import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/captured_photo_model.dart';
import '../../domain/entities/captured_photo_entity.dart';

class CameraException implements Exception {
  final String code;
  final String message;
  const CameraException(this.code, this.message);
}

abstract class CameraDataSource {
  Future<CapturedPhotoModel> takePhoto();
  Future<CapturedPhotoModel> pickFromGallery();
  Future<bool> checkPermission();
  Future<bool> requestPermission();
}

class CameraDataSourceImpl implements CameraDataSource {
  final ImagePicker _picker = ImagePicker();
  static const _maxWidth = 1080.0;
  static const _maxHeight = 1080.0;
  static const _quality = 85;

  @override
  Future<bool> checkPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  @override
  Future<bool> requestPermission() async {
    final current = await Permission.camera.status;
    if (current.isGranted) return true;
    if (current.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    final result = await Permission.camera.request();
    return result.isGranted;
  }

  @override
  Future<CapturedPhotoModel> takePhoto() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      imageQuality: _quality,
    );
    if (file == null) {
      throw const CameraException("cancelled", "Usuario canceló");
    }
    return CapturedPhotoModel.fromXFile(file, source: PhotoSource.camera);
  }

  @override
  Future<CapturedPhotoModel> pickFromGallery() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      imageQuality: _quality,
    );
    if (file == null) {
      throw const CameraException("cancelled", "Usuario canceló");
    }
    return CapturedPhotoModel.fromXFile(file, source: PhotoSource.gallery);
  }
}
