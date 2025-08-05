import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetFeaturedProducts {
  final ProductRepository repository;

  GetFeaturedProducts({required this.repository});

  Future<List<Product>> call() async {
    return await repository.getFeaturedProducts();
  }
}
