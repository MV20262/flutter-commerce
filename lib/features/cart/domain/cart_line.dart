import '../../catalog/domain/product.dart';

class CartLine {
  const CartLine(this.product, this.quantity);
  final Product product;
  final int quantity;
  int get subtotalCents => product.priceCents * quantity;
}
