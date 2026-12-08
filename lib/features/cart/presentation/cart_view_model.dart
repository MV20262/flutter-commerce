import 'package:flutter/foundation.dart';

import '../../catalog/domain/product.dart';
import '../application/cart_service.dart';
import '../domain/cart_line.dart';

class CartViewModel extends ChangeNotifier {
  CartViewModel(this.cart);
  final CartService cart;

  List<CartLine> get lines => cart.lines.toList();
  int get totalCents => cart.totalCents;
  int quantityOf(int id) => cart.quantityOf(id);
  int availableQuantity(Product product) => cart.availableQuantity(product);

  bool add(Product product, int quantity) {
    final changed = cart.add(product, quantity);
    if (changed) notifyListeners();
    return changed;
  }

  void decrease(int id) {
    if (cart.decrease(id)) notifyListeners();
  }

  void remove(int id) {
    if (cart.remove(id)) notifyListeners();
  }
}
