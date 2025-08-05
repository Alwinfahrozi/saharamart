// ================================
// lib/features/orders/presentation/bloc/orders_state.dart
// ================================
import '../../domain/entities/order.dart';

abstract class OrdersState {}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<Order> activeOrders;
  final List<Order> completedOrders;
  final List<Order> cancelledOrders;

  OrdersLoaded({
    required this.activeOrders,
    required this.completedOrders,
    required this.cancelledOrders,
  });
}

class OrdersError extends OrdersState {
  final String message;

  OrdersError({required this.message});
}

class OrderDetailLoaded extends OrdersState {
  final Order order;

  OrderDetailLoaded({required this.order});
}