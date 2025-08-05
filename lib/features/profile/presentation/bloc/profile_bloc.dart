import 'package:flutter_bloc/flutter_bloc.dart';

// Cart Events
abstract class CartEvent {}
class CartInitialized extends CartEvent {}

// Cart States
abstract class CartState {}
class CartInitial extends CartState {}

// Cart BLoC
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartInitial()) {
    on<CartInitialized>((event, emit) {
      emit(CartInitial());
    });
  }
}