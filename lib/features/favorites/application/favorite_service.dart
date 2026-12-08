import '../../catalog/domain/product.dart';
import '../domain/favorite_repository.dart';

class FavoriteService {
  const FavoriteService(this.repository);
  final FavoriteRepository repository;

  Future<List<Product>> getFavorites() => repository.getFavorites();

  Future<List<Product>> toggleFavorite(Product item) async {
    await repository.toggleFavorite(item);
    return getFavorites();
  }

  Future<List<Product>> removeFavorite(String id) async {
    await repository.removeFavorite(id);
    return getFavorites();
  }
}
