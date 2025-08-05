abstract class CatalogEvent {}

class CatalogInitializeRequested extends CatalogEvent {}

class CatalogProductsRequested extends CatalogEvent {
  final int page;
  final String? category;
  final String? search;

  CatalogProductsRequested({
    this.page = 1,
    this.category,
    this.search,
  });
}

class CatalogCategoriesRequested extends CatalogEvent {}

class CatalogProductDetailRequested extends CatalogEvent {
  final String productId;

  CatalogProductDetailRequested({required this.productId});
}

class CatalogSearchRequested extends CatalogEvent {
  final String query;

  CatalogSearchRequested({required this.query});
}

class CatalogRefreshRequested extends CatalogEvent {}
