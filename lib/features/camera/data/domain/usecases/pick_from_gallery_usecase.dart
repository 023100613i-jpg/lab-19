import 'package:image_picker/image_picker.dart';

abstract class PickFromGalleryUsecase {
  Future<XFile?> call();
}
