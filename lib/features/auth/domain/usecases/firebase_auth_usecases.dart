// ============================================================================
//  features/auth/domain/usecases/firebase_auth_usecases.dart  (Lab 15)
// ============================================================================

import '../../../../core/usecases/usecase.dart';
import '../entities/firebase_user_entity.dart';
import '../repositories/firebase_auth_repository.dart';

class SignInWithGoogleUseCase implements UseCase<FirebaseUserEntity, NoParams> {
  final FirebaseAuthRepository repository;
  const SignInWithGoogleUseCase({required this.repository});

  @override
  Future<FirebaseUserEntity> call(NoParams params) async {
    final result = await repository.signInWithGoogle();
    return result.fold(
      (failure) => throw failure,
      (user) => user,
    );
  }
}

class SignInWithAppleUseCase implements UseCase<FirebaseUserEntity, NoParams> {
  final FirebaseAuthRepository repository;
  const SignInWithAppleUseCase({required this.repository});

  @override
  Future<FirebaseUserEntity> call(NoParams params) async {
    final result = await repository.signInWithApple();
    return result.fold(
      (failure) => throw failure,
      (user) => user,
    );
  }
}

class FirebaseSignOutUseCase implements UseCase<void, NoParams> {
  final FirebaseAuthRepository repository;
  const FirebaseSignOutUseCase({required this.repository});

  @override
  Future<void> call(NoParams params) async {
    final result = await repository.signOut();
    result.fold(
      (failure) => throw failure,
      (success) => success,
    );
  }
}

class GetFirebaseCurrentUserUseCase {
  final FirebaseAuthRepository repository;
  const GetFirebaseCurrentUserUseCase({required this.repository});

  Future<FirebaseUserEntity?> call() => repository.getCurrentUser();
}
