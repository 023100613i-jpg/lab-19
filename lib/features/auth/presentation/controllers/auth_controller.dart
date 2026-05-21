// ============================================================================
//  features/auth/presentation/controllers/auth_controller.dart  (Lab 15)
//
//  AuthController actualizado para Firebase.
//  Estado: FirebaseUserEntity? (null = no autenticado)
//  Métodos: signInWithGoogle(), signInWithApple(), signOut()
//  isAuthenticatedProvider viene de firebase_providers.dart (no se redefine aquí)
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/firebase_user_entity.dart';
import '../../domain/usecases/firebase_auth_usecases.dart';

// ✅ CORREGIDO: Exportar correctamente los providers
export '../../../../core/providers/firebase_providers.dart'
    show isAuthenticatedProvider, authStateProvider, firebaseAuthProvider;

final authProvider = AsyncNotifierProvider<AuthController, FirebaseUserEntity?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<FirebaseUserEntity?> {
  late SignInWithGoogleUseCase _signInGoogle;
  late SignInWithAppleUseCase _signInApple;
  late FirebaseSignOutUseCase _signOut;
  late GetFirebaseCurrentUserUseCase _getCurrentUser;

  @override
  Future<FirebaseUserEntity?> build() async {
    _signInGoogle = sl<SignInWithGoogleUseCase>();
    _signInApple = sl<SignInWithAppleUseCase>();
    _signOut = sl<FirebaseSignOutUseCase>();
    _getCurrentUser = sl<GetFirebaseCurrentUserUseCase>();

    // Recupera usuario de la sesión persistida por Firebase SDK
    return _getCurrentUser.call();
  }

  /// Inicia sesión con Google. Retorna null en éxito, mensaje de error si falla.
  Future<String?> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final user = await _signInGoogle(const NoParams());
      state = AsyncValue.data(user);
      return null;
    } catch (e) {
      state = const AsyncValue.data(null);
      return e.toString();
    }
  }

  /// Inicia sesión con Apple. Retorna null en éxito, mensaje de error si falla.
  Future<String?> signInWithApple() async {
    state = const AsyncValue.loading();
    try {
      final user = await _signInApple(const NoParams());
      state = AsyncValue.data(user);
      return null;
    } catch (e) {
      state = const AsyncValue.data(null);
      return e.toString();
    }
  }

  /// Cierra sesión en Firebase y Google.
  Future<void> signOut() async {
    await _signOut(const NoParams());
    state = const AsyncValue.data(null);
  }

  bool get isAuthenticated => state.valueOrNull?.isAuthenticated ?? false;
}
