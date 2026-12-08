import 'dart:convert';

import '../../catalog/domain/product.dart';
import '../../catalog/infrastructure/remote/product_dto.dart';
import '../domain/favorite_repository.dart';
import 'favorite_dao.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  const FavoriteRepositoryImpl(this.dao);
  final FavoriteDao dao;

  @override
  Future<List<Product>> getFavorites() async {
    final rows = await dao.getFavorites();
    return rows
        .map((row) => ProductDto.fromJson(jsonDecode(row)).toDomain())
        .toList();
  }

  @override
  Future<void> toggleFavorite(Product item) => dao.toggleFavorite(
    item.id.toString(),
    jsonEncode(ProductDto.toJson(item)),
  );

  @override
  Future<void> removeFavorite(String id) => dao.removeFavorite(id);
}
