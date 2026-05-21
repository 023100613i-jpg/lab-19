// lib/features/products/domain/repositories/product_repository.dart
import 'package:dartz/dartz.dart';
import '../entities/product_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getProducts();

  // Cambiar de getProductDetail a getProductById (o viceversa)
  Future<Either<Failure, ProductEntity>> getProductDetail(int id);

  Future<Either<Failure, List<ProductEntity>>> searchProducts(String query);

  Future<Either<Failure, List<ProductEntity>>> getProductsByCategory(
      ProductCategory category);

  Future<Either<Failure, void>> cacheProducts(List<ProductEntity> products);
}
