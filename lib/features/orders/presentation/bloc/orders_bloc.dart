// ================================
// lib/features/orders/presentation/bloc/orders_bloc.dart
// ================================
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/database_service.dart';
import '../../../../shared/enums/order_status.dart';
import '../../domain/entities/order.dart';
import 'orders_event.dart';
import 'orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final DatabaseService _databaseService;

  OrdersBloc(this._databaseService) : super(OrdersInitial()) {
    on<OrdersRequested>(_onOrdersRequested);
    on<OrderDetailRequested>(_onOrderDetailRequested);
    on<OrderTrackingRequested>(_onOrderTrackingRequested);
    on<OrderCancelRequested>(_onOrderCancelRequested);
  }

  void _onOrdersRequested(
      OrdersRequested event,
      Emitter<OrdersState> emit,
      ) async {
    emit(OrdersLoading());
    try {
      final ordersData = await _databaseService.getOrders();
      final orders = ordersData.map((data) => Order.fromJson(data)).toList();

      final activeOrders = orders
          .where((order) => [
        OrderStatus.pending,
        OrderStatus.confirmed,
        OrderStatus.preparing,
        OrderStatus.onTheWay,
      ].contains(order.status))
          .toList();

      final completedOrders = orders
          .where((order) => order.status == OrderStatus.delivered)
          .toList();

      final cancelledOrders = orders
          .where((order) => order.status == OrderStatus.cancelled)
          .toList();

      emit(OrdersLoaded(
        activeOrders: activeOrders,
        completedOrders: completedOrders,
        cancelledOrders: cancelledOrders,
      ));
    } catch (e) {
      emit(OrdersError(message: e.toString()));
    }
  }

  void _onOrderDetailRequested(
      OrderDetailRequested event,
      Emitter<OrdersState> emit,
      ) async {
    try {
      final orderData = await _databaseService.getOrderDetail(event.orderId);
      if (orderData != null) {
        final order = Order.fromJson(orderData);
        emit(OrderDetailLoaded(order: order));
      } else {
        emit(OrdersError(message: 'Order not found'));
      }
    } catch (e) {
      emit(OrdersError(message: e.toString()));
    }
  }

  void _onOrderTrackingRequested(
      OrderTrackingRequested event,
      Emitter<OrdersState> emit,
      ) async {
    try {
      final trackingData = await _databaseService.trackOrder(event.orderId);
      // Handle tracking data
    } catch (e) {
      emit(OrdersError(message: e.toString()));
    }
  }

  void _onOrderCancelRequested(
      OrderCancelRequested event,
      Emitter<OrdersState> emit,
      ) async {
    try {
      // Implement order cancellation
      add(OrdersRequested()); // Refresh orders
    } catch (e) {
      emit(OrdersError(message: e.toString()));
    }
  }
}