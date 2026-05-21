// lib/features/products/domain/usecases/search_products_usecase.dart
import 'package:dartz/dartz.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';
import '../../../../core/errors/failures.dart';

class SearchProductsParams {
  final String query;
  SearchProductsParams({required this.query});
}

class SearchProductsUseCase {
  final ProductRepository repository;

  SearchProductsUseCase(this.repository);

  Future<Either<Failure, List<ProductEntity>>> call(
      SearchProductsParams params) async {
    return await repository.searchProducts(params.query);
  }
}
