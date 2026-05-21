import '../../../../core/usecases/usecase.dart'; // Asegúrate de tener tu clase UseCase base
import '../entities/artisan_entity.dart';
import '../repositories/artisan_repository.dart';

class GetArtisansUseCase implements UseCase<List<ArtisanEntity>, NoParams> {
  final ArtisanRepository repository;

  GetArtisansUseCase(this.repository);

  @override
  Future<List<ArtisanEntity>> call(NoParams params) async {
    final result = await repository.getArtisans();
    return result.fold(
      (failure) => throw failure,
      (artisans) => artisans,
    );
  }
}
