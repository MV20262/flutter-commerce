import 'package:flutter/foundation.dart';

import '../../catalog/domain/product.dart';
import '../application/favorite_service.dart';

class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(this.service);
  final FavoriteService service;

  List<Product> items = [];
  bool busy = false;
  bool _disposed = false;
  String? error;
  bool isFavorite(Product item) =>
      items.any((favorite) => favorite.id == item.id);

  Future<bool> load() => _run(service.getFavorites);
  Future<bool> toggle(Product item) => _run(() => service.toggleFavorite(item));
  Future<bool> remove(Product item) =>
      _run(() => service.removeFavorite(item.id.toString()));

  Future<bool> _run(Future<List<Product>> Function() operation) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      items = await operation();
      return true;
    } catch (_) {
      error = 'No se pudieron actualizar los favoritos.';
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
