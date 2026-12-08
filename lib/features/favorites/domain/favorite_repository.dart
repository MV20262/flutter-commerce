import '../../catalog/domain/product.dart';

abstract interface class FavoriteRepository {
  Future<List<Product>> getFavorites();
  Future<void> toggleFavorite(Product item);
  Future<void> removeFavorite(String id);
}
