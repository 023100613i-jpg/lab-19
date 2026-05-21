// lib/core/usecases/usecase.dart

/// Base class for all use cases
abstract class UseCase<T, P> {
  Future<T> call(P params);
}

/// Use when the use case doesn't require parameters
class NoParams {
  const NoParams();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoParams;
  }

  @override
  int get hashCode => runtimeType.hashCode;
}
