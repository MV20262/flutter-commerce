import '../domain/product.dart';
import '../domain/product_repository.dart';

class GetProductsUseCase {
  const GetProductsUseCase(this.repository);
  final ProductRepository repository;

  Future<List<Product>> execute(String token) => repository.getProducts(token);
}
