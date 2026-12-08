import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/remote_image.dart';
import '../../cart/presentation/cart_view_model.dart';
import '../../cart/presentation/quantity_control.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../../favorites/presentation/favorites_view_model.dart';
import '../domain/product.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    required this.favorites,
    required this.cart,
  });
  final Product product;
  final FavoritesViewModel favorites;
  final CartViewModel cart;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final cart = widget.cart;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [FavoriteButton(item: product, viewModel: widget.favorites)],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, child) {
            final available = cart.availableQuantity(product);
            final selected = quantity.clamp(0, available);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: SizedBox(
                    height: 240,
                    child: RemoteImage(product.imageUrl, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Precio: ${product.priceLabel}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(product.description),
                const SizedBox(height: 12),
                Text(
                  'Stock: ${product.stock} · En el carrito: ${cart.quantityOf(product.id)}',
                ),
                const SizedBox(height: 12),
                QuantityControl(
                  quantity: selected,
                  onDecrease: selected > 1
                      ? () => setState(() => quantity = selected - 1)
                      : null,
                  onIncrease: selected < available
                      ? () => setState(() => quantity = selected + 1)
                      : null,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: available == 0
                      ? null
                      : () {
                          if (!cart.add(product, selected)) return;
                          setState(() => quantity = 1);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Producto agregado al carrito.'),
                            ),
                          );
                        },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(
                    available == 0
                        ? 'Sin unidades disponibles'
                        : 'Agregar al carrito',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
