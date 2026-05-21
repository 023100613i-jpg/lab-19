import 'package:dartz/dartz.dart';

abstract class TakePhotoUseCase {
  Future<Either<Exception, String>> call();
}
