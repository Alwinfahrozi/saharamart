import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';
import 'catalog_event.dart';
import 'catalog_state.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final DatabaseService _databaseService;

  CatalogBloc(this._databaseService) : super(CatalogInitial()) {
    on<CatalogInitializeRequested>(_onInitializeRequested);
    on<CatalogProductsRequested>(_onProductsRequested);
    on<CatalogCategoriesRequested>(_onCategoriesRequested);
    on<CatalogProductDetailRequested>(_onProductDetailRequested);
    on<CatalogSearchRequested>(_onSearchRequested);
    on<CatalogRefreshRequested>(_onRefreshRequested);
  }

  void _onInitializeRequested(CatalogInitializeRequested event, Emitter<CatalogState> emit) async {
    emit(CatalogLoading());
    try {
      final categoriesData = await _databaseService.getCategories();
      final productsData = await _databaseService.getProducts();

      final categories = categoriesData.map((data) => Category.fromJson(data)).toList();
      final products = productsData.map((data) => Product.fromJson(data)).toList();

      emit(CatalogLoaded(
        products: products,
        categories: categories,
      ));
    } catch (e) {
      print('Error loading initial data: $e'); // Debugging log
      emit(CatalogError(message: e.toString()));
    }
  }

  void _onProductsRequested(CatalogProductsRequested event, Emitter<CatalogState> emit) async {
    if (state is CatalogLoaded && event.page > 1) {
      try {
        final currentState = state as CatalogLoaded;
        final productsData = await _databaseService.getProducts(
          page: event.page,
          category: event.category ?? '',
          search: event.search ?? '',
        );

        final newProducts = productsData.map((data) => Product.fromJson(data)).toList();
        final hasReachedMax = newProducts.length < 20;

        emit(currentState.copyWith(
          products: [...currentState.products, ...newProducts],
          hasReachedMax: hasReachedMax,
          currentPage: event.page,
        ));
      } catch (e) {
        print('Error fetching more products: $e'); // Debugging log
        emit(CatalogError(message: e.toString()));
      }
    } else {
      emit(CatalogLoading());
      try {
        final productsData = await _databaseService.getProducts(
          page: event.page,
          category: event.category ?? '',
          search: event.search ?? '',
        );

        final products = productsData.map((data) => Product.fromJson(data)).toList();
        final categories = state is CatalogLoaded ? (state as CatalogLoaded).categories : <Category>[];

        emit(CatalogLoaded(
          products: products,
          categories: categories,
          currentPage: event.page,
          hasReachedMax: products.length < 20,
        ));
      } catch (e) {
        print('Error fetching products: $e'); // Debugging log
        emit(CatalogError(message: e.toString()));
      }
    }
  }

  void _onCategoriesRequested(CatalogCategoriesRequested event, Emitter<CatalogState> emit) async {
    try {
      final categoriesData = await _databaseService.getCategories();
      final categories = categoriesData.map((data) => Category.fromJson(data)).toList();

      if (state is CatalogLoaded) {
        final currentState = state as CatalogLoaded;
        emit(currentState.copyWith(categories: categories));
      } else {
        emit(CatalogLoaded(products: [], categories: categories));
      }
    } catch (e) {
      print('Error loading categories: $e'); // Debugging log
      emit(CatalogError(message: e.toString()));
    }
  }

  void _onProductDetailRequested(CatalogProductDetailRequested event, Emitter<CatalogState> emit) async {
    emit(CatalogProductDetailLoading());
    try {
      final productData = await _databaseService.getProductDetail(event.productId);
      if (productData != null) {
        final product = Product.fromJson(productData);
        emit(CatalogProductDetailLoaded(product: product));
      } else {
        print('Product not found for ID: ${event.productId}'); // Debugging log
        emit(CatalogError(message: 'Product not found'));
      }
    } catch (e) {
      print('Error loading product details: $e'); // Debugging log
      emit(CatalogProductDetailError(message: e.toString()));
    }
  }

  void _onSearchRequested(CatalogSearchRequested event, Emitter<CatalogState> emit) async {
    add(CatalogProductsRequested(search: event.query ?? ''));
  }

  void _onRefreshRequested(CatalogRefreshRequested event, Emitter<CatalogState> emit) async {
    add(CatalogInitializeRequested());
  }
}
