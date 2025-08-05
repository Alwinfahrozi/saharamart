// ================================
// lib/features/cart/presentation/bloc/cart_event.dart
// ================================
import '../../domain/entities/cart_item.dart';
import '../../../catalog/domain/entities/product.dart';

abstract class CartEvent {}

class CartInitializeRequested extends CartEvent {}

class CartItemAdded extends CartEvent {
  final Product product;
  final int quantity;

  CartItemAdded({
    required this.product,
    this.quantity = 1,
  });
}

class CartItemRemoved extends CartEvent {
  final String productId;

  CartItemRemoved({required this.productId});
}

class CartItemQuantityUpdated extends CartEvent {
  final String productId;
  final int quantity;

  CartItemQuantityUpdated({
    required this.productId,
    required this.quantity,
  });
}

class CartCleared extends CartEvent {}

class CartItemIncremented extends CartEvent {
  final String productId;

  CartItemIncremented({required this.productId});
}

class CartItemDecremented extends CartEvent {
  final String productId;

  CartItemDecremented({required this.productId});
}
