// ================================
// lib/features/cart/presentation/bloc/cart_bloc.dart
// ================================
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_item.dart';
import '../../../catalog/domain/entities/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  Cart _cart = Cart.empty();

  CartBloc() : super(CartInitial()) {
    on<CartInitializeRequested>(_onInitializeRequested);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartItemQuantityUpdated>(_onItemQuantityUpdated);
    on<CartItemIncremented>(_onItemIncremented);
    on<CartItemDecremented>(_onItemDecremented);
    on<CartCleared>(_onCartCleared);
  }

  void _onInitializeRequested(
      CartInitializeRequested event,
      Emitter<CartState> emit,
      ) {
    // Load cart from local storage
    // For now, emit empty cart
    emit(CartLoaded(cart: _cart));
  }

  void _onItemAdded(
      CartItemAdded event,
      Emitter<CartState> emit,
      ) {
    try {
      final existingItemIndex = _cart.items.indexWhere(
            (item) => item.product.id == event.product.id,
      );

      List<CartItem> updatedItems = List.from(_cart.items);

      if (existingItemIndex >= 0) {
        // Update existing item quantity
        final existingItem = updatedItems[existingItemIndex];
        updatedItems[existingItemIndex] = existingItem.copyWith(
          quantity: existingItem.quantity + event.quantity,
        );
      } else {
        // Add new item
        final newItem = CartItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          product: event.product,
          quantity: event.quantity,
          addedAt: DateTime.now(),
        );
        updatedItems.add(newItem);
      }

      _cart = _cart.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );

      emit(CartLoaded(cart: _cart));
    } catch (e) {
      emit(CartError(message: 'Gagal menambahkan item ke keranjang'));
    }
  }

  void _onItemRemoved(
      CartItemRemoved event,
      Emitter<CartState> emit,
      ) {
    try {
      final updatedItems = _cart.items
          .where((item) => item.product.id != event.productId)
          .toList();

      _cart = _cart.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );

      emit(CartLoaded(cart: _cart));
    } catch (e) {
      emit(CartError(message: 'Gagal menghapus item dari keranjang'));
    }
  }

  void _onItemQuantityUpdated(
      CartItemQuantityUpdated event,
      Emitter<CartState> emit,
      ) {
    try {
      if (event.quantity <= 0) {
        add(CartItemRemoved(productId: event.productId));
        return;
      }

      final updatedItems = _cart.items.map((item) {
        if (item.product.id == event.productId) {
          return item.copyWith(quantity: event.quantity);
        }
        return item;
      }).toList();

      _cart = _cart.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );

      emit(CartLoaded(cart: _cart));
    } catch (e) {
      emit(CartError(message: 'Gagal mengupdate quantity item'));
    }
  }

  void _onItemIncremented(
      CartItemIncremented event,
      Emitter<CartState> emit,
      ) {
    final item = _cart.items.firstWhere(
          (item) => item.product.id == event.productId,
    );

    add(CartItemQuantityUpdated(
      productId: event.productId,
      quantity: item.quantity + 1,
    ));
  }

  void _onItemDecremented(
      CartItemDecremented event,
      Emitter<CartState> emit,
      ) {
    final item = _cart.items.firstWhere(
          (item) => item.product.id == event.productId,
    );

    add(CartItemQuantityUpdated(
      productId: event.productId,
      quantity: item.quantity - 1,
    ));
  }

  void _onCartCleared(
      CartCleared event,
      Emitter<CartState> emit,
      ) {
    try {
      _cart = Cart.empty();
      emit(CartLoaded(cart: _cart));
    } catch (e) {
      emit(CartError(message: 'Gagal mengosongkan keranjang'));
    }
  }
}
