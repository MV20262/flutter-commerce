import 'package:flutter/foundation.dart';

import '../application/get_products_use_case.dart';
import '../domain/product.dart';

class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel(this.getProducts, this.token);
  final GetProductsUseCase getProducts;
  final String token;
  bool _disposed = false;

  List<Product> products = [];
  bool isLoading = false;
  String? error;

  Future<void> load() async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      products = await getProducts.execute(token);
    } catch (_) {
      error = 'No se pudieron cargar los productos.';
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
