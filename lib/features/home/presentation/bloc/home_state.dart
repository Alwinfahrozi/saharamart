// ================================
// lib/features/home/presentation/bloc/home_state.dart
// ================================
import '../../domain/entities/banner.dart';
import '../../domain/entities/promo.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/category.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Banner> banners;
  final List<Promo> promos;
  final List<Category> categories;
  final List<Product> featuredProducts;

  HomeLoaded({
    required this.banners,
    required this.promos,
    required this.categories,
    required this.featuredProducts,
  });

  HomeLoaded copyWith({
    List<Banner>? banners,
    List<Promo>? promos,
    List<Category>? categories,
    List<Product>? featuredProducts,
  }) {
    return HomeLoaded(
      banners: banners ?? this.banners,
      promos: promos ?? this.promos,
      categories: categories ?? this.categories,
      featuredProducts: featuredProducts ?? this.featuredProducts,
    );
  }
}

class HomeError extends HomeState {
  final String message;

  HomeError({required this.message});
}