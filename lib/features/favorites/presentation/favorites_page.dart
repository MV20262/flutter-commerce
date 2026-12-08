import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/status_panel.dart';
import '../../catalog/presentation/product_card.dart';
import 'favorites_view_model.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.viewModel});
  final FavoritesViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, child) {
      if (viewModel.error case final error?) {
        return StatusPanel(error, onRetry: viewModel.load);
      }
      if (viewModel.items.isEmpty) {
        return viewModel.busy
            ? const Center(child: CircularProgressIndicator())
            : const StatusPanel('Todavía no hay favoritos.');
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.items.length,
        itemBuilder: (context, index) {
          final product = viewModel.items[index];
          return Dismissible(
            key: ValueKey(product.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Theme.of(context).colorScheme.errorContainer,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: const Icon(Icons.delete_outline),
            ),
            confirmDismiss: (_) async {
              await viewModel.remove(product);
              return false;
            },
            child: ProductCard(
              product: product,
              action: IconButton(
                tooltip: 'Eliminar favorito',
                onPressed: viewModel.busy
                    ? null
                    : () => viewModel.remove(product),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          );
        },
      );
    },
  );
}
