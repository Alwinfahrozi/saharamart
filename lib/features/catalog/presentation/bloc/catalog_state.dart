import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';

abstract class CatalogState {}

class CatalogInitial extends CatalogState {}

class CatalogLoading extends CatalogState {}

class CatalogLoaded extends CatalogState {
  final List<Product> products;
  final List<Category> categories;
  final bool hasReachedMax;
  final int currentPage;

  CatalogLoaded({
    required this.products,
    required this.categories,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  CatalogLoaded copyWith({
    List<Product>? products,
    List<Category>? categories,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return CatalogLoaded(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class CatalogError extends CatalogState {
  final String message;

  CatalogError({required this.message});
}

class CatalogProductDetailLoading extends CatalogState {}

class CatalogProductDetailLoaded extends CatalogState {
  final Product product;

  CatalogProductDetailLoaded({required this.product});
}

class CatalogProductDetailError extends CatalogState {
  final String message;

  CatalogProductDetailError({required this.message});
}
