// ================================
// lib/features/home/presentation/bloc/home_bloc.dart
// ================================
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/banner.dart';
import '../../domain/entities/promo.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/category.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final DatabaseService _databaseService;  // Fixed variable name

  HomeBloc(this._databaseService) : super(HomeInitial()) {  // Fixed parameter name
    on<HomeInitializeRequested>(_onInitializeRequested);
    on<HomeBannersRequested>(_onBannersRequested);
    on<HomePromosRequested>(_onPromosRequested);
    on<HomeRefreshRequested>(_onRefreshRequested);
  }

  void _onInitializeRequested(
      HomeInitializeRequested event,
      Emitter<HomeState> emit,
      ) async {
    emit(HomeLoading());
    try {
      final bannersData = await _databaseService.getBanners();  // Fixed service name
      final promosData = await _databaseService.getPromos();
      final categoriesData = await _databaseService.getCategories();
      final productsData = await _databaseService.getProducts(limit: 10); // Featured products

      final banners = bannersData
          .map((data) => Banner.fromJson(data))
          .where((banner) => banner.isActive && banner.isValidDate)
          .toList();

      final promos = promosData
          .map((data) => Promo.fromJson(data))
          .where((promo) => promo.isActive && promo.isValidDate)
          .toList();

      final categories = categoriesData
          .map((data) => Category.fromJson(data))
          .where((category) => category.isActive)
          .toList();

      final featuredProducts = productsData
          .map((data) => Product.fromJson(data))
          .where((product) => product.isActive && product.inStock)
          .toList();

      emit(HomeLoaded(
        banners: banners,
        promos: promos,
        categories: categories,
        featuredProducts: featuredProducts,
      ));
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }

  void _onBannersRequested(
      HomeBannersRequested event,
      Emitter<HomeState> emit,
      ) async {
    try {
      final bannersData = await _databaseService.getBanners();
      final banners = bannersData
          .map((data) => Banner.fromJson(data))
          .where((banner) => banner.isActive && banner.isValidDate)
          .toList();

      if (state is HomeLoaded) {
        final currentState = state as HomeLoaded;
        emit(currentState.copyWith(banners: banners));
      }
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }

  void _onPromosRequested(
      HomePromosRequested event,
      Emitter<HomeState> emit,
      ) async {
    try {
      final promosData = await _databaseService.getPromos();
      final promos = promosData
          .map((data) => Promo.fromJson(data))
          .where((promo) => promo.isActive && promo.isValidDate)
          .toList();

      if (state is HomeLoaded) {
        final currentState = state as HomeLoaded;
        emit(currentState.copyWith(promos: promos));
      }
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }

  void _onRefreshRequested(
      HomeRefreshRequested event,
      Emitter<HomeState> emit,
      ) async {
    add(HomeInitializeRequested());
  }
}