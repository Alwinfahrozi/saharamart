// ================================
// lib/features/home/presentation/bloc/home_event.dart
// ================================
abstract class HomeEvent {}

class HomeInitializeRequested extends HomeEvent {}

class HomeBannersRequested extends HomeEvent {}

class HomePromosRequested extends HomeEvent {}

class HomeRefreshRequested extends HomeEvent {}