// lib/features/products/domain/usecases/get_product_detail_usecase.dart
import 'package:dartz/dartz.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';
import '../../../../core/errors/failures.dart';

class GetProductDetailParams {
  final int id;

  const GetProductDetailParams({required this.id});
}

class GetProductDetailUseCase {
  final ProductRepository repository;

  GetProductDetailUseCase(this.repository);

  Future<Either<Failure, ProductEntity>> call(
      GetProductDetailParams params) async {
    return await repository.getProductDetail(params.id);
  }
}
