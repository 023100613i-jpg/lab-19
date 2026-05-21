// lib/features/camera/domain/usecases/pick_from_gallery_usecase.dart
import 'package:artesanias_andinas_lab13/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

import '../entities/captured_photo_entity.dart';
import '../repositories/camera_repository.dart';
import '../../../../core/usecases/usecase.dart';

class PickFromGalleryUseCase
    implements UseCase<Either<Failure, CapturedPhotoEntity>, NoParams> {
  final CameraRepository repository;

  PickFromGalleryUseCase(this.repository);

  @override
  Future<Either<Failure, CapturedPhotoEntity>> call(NoParams params) async {
    return await repository.pickFromGallery();
  }
}
