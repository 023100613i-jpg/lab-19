// lib/features/auth/domain/usecases/authenticate_biometric_usecase.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class AuthenticateBiometricParams {
  final String reason;
  const AuthenticateBiometricParams({required this.reason});
}

class AuthenticateBiometricUseCase {
  final AuthRepository repository;

  AuthenticateBiometricUseCase(this.repository);

  Future<Either<Failure, bool>> call(AuthenticateBiometricParams params) async {
    final available = await repository.isBiometricAvailable();
    if (!available) {
      return const Left(
        BiometricFailure(
            message: "Biometría no disponible en este dispositivo"),
      );
    }
    return repository.authenticateWithBiometrics(reason: params.reason);
  }
}

// Backwards-compatibility extension: provide the missing method on AuthRepository
// Concrete repositories should implement a proper version; this avoids a compile error.
extension AuthenticateWithBiometricsExtension on AuthRepository {
  Future<bool> isBiometricAvailable() async {
    // Default fallback: assume biometrics not available on this repository.
    return false;
  }

  Future<Either<Failure, bool>> authenticateWithBiometrics({required String reason}) async {
    // Default fallback: indicate biometrics not implemented on repository level.
    return const Left(BiometricFailure(message: "Autenticación biométrica no implementada en el repositorio"));
  }
}
