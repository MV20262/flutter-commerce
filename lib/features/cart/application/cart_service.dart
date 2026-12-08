import '../../catalog/domain/product.dart';
import '../domain/cart_line.dart';

class CartService {
  final Map<int, CartLine> _lines = {};

  Iterable<CartLine> get lines => _lines.values;
  int get totalCents =>
      lines.fold(0, (total, line) => total + line.subtotalCents);

  int quantityOf(int id) => _lines[id]?.quantity ?? 0;

  int availableQuantity(Product product) =>
      product.availableAfter(quantityOf(product.id));

  bool add(Product product, int quantity) {
    if (quantity < 1 || quantity > availableQuantity(product)) return false;
    _lines[product.id] = CartLine(product, quantityOf(product.id) + quantity);
    return true;
  }

  bool decrease(int id) {
    final line = _lines[id];
    if (line == null || line.quantity <= 1) return false;
    _lines[id] = CartLine(line.product, line.quantity - 1);
    return true;
  }

  bool remove(int id) => _lines.remove(id) != null;
}
