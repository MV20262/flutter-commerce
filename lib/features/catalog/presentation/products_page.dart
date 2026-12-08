import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/status_panel.dart';
import '../../cart/presentation/cart_view_model.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../../favorites/presentation/favorites_view_model.dart';
import 'product_card.dart';
import 'product_detail_page.dart';
import 'products_view_model.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({
    super.key,
    required this.viewModel,
    required this.favorites,
    required this.cart,
  });
  final ProductsViewModel viewModel;
  final FavoritesViewModel favorites;
  final CartViewModel cart;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, child) {
      if (viewModel.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (viewModel.error case final error?) {
        return StatusPanel(error, onRetry: viewModel.load);
      }
      if (viewModel.products.isEmpty) {
        return const StatusPanel('No hay productos disponibles.');
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.products.length,
        itemBuilder: (context, index) {
          final product = viewModel.products[index];
          return ProductCard(
            product: product,
            action: FavoriteButton(item: product, viewModel: favorites),
            onOpen: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(
                  product: product,
                  favorites: favorites,
                  cart: cart,
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
