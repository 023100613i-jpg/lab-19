// ============================================================================
//  features/orders/domain/usecases/create_order_usecase.dart
// ============================================================================

import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class CreateOrderParams extends Equatable {
  final String buyerId;
  final String artisanId;
  final int productId;
  final String productName;
  final double price;
  final int quantity;

  const CreateOrderParams({
    required this.buyerId,
    required this.artisanId,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  @override
  List<Object?> get props =>
      [buyerId, artisanId, productId, productName, price, quantity];
}

class CreateOrderUseCase implements UseCase<OrderEntity, CreateOrderParams> {
  final OrderRepository repository;
  const CreateOrderUseCase({required this.repository});

  @override
  Future<OrderEntity> call(CreateOrderParams params) async {
    return repository.createOrder(
      buyerId: params.buyerId,
      artisanId: params.artisanId,
      productId: params.productId,
      productName: params.productName,
      price: params.price,
      quantity: params.quantity,
    ).then((either) => either.fold(
      (failure) => throw failure,
      (order) => order,
    ));
  }
}
