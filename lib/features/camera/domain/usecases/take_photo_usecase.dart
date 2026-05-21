// lib/features/camera/domain/usecases/take_photo_usecase.dart
import 'package:dartz/dartz.dart';
import '../entities/captured_photo_entity.dart';
import '../repositories/camera_repository.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/errors/failures.dart';

class TakePhotoUseCase
    implements UseCase<Either<Failure, CapturedPhotoEntity>, NoParams> {
  final CameraRepository repository;

  TakePhotoUseCase(this.repository);

  @override
  Future<Either<Failure, CapturedPhotoEntity>> call(NoParams params) async {
    return await repository.takePhoto();
  }
}
