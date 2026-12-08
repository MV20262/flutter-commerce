import '../domain/product.dart';
import '../domain/product_repository.dart';
import 'remote/product_api.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this.api);
  final ProductApi api;

  @override
  Future<List<Product>> getProducts(String token) async =>
      (await api.getProducts(token)).map((dto) => dto.toDomain()).toList();
}
