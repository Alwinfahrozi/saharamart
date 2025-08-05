// ================================
// lib/features/orders/presentation/bloc/orders_event.dart
// ================================
abstract class OrdersEvent {}

class OrdersRequested extends OrdersEvent {}

class OrderDetailRequested extends OrdersEvent {
  final String orderId;

  OrderDetailRequested({required this.orderId});
}

class OrderTrackingRequested extends OrdersEvent {
  final String orderId;

  OrderTrackingRequested({required this.orderId});
}

class OrderCancelRequested extends OrdersEvent {
  final String orderId;

  OrderCancelRequested({required this.orderId});
}


