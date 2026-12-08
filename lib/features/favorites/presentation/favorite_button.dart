import 'package:material_ui/material_ui.dart';

import '../../catalog/domain/product.dart';
import 'favorites_view_model.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.item,
    required this.viewModel,
  });
  final Product item;
  final FavoritesViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, child) {
      final isFavorite = viewModel.isFavorite(item);
      return IconButton(
        tooltip: isFavorite ? 'Quitar de favoritos' : 'Guardar en favoritos',
        onPressed: viewModel.busy
            ? null
            : () async {
                final saved = await viewModel.toggle(item);
                if (!saved && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo cambiar el favorito.'),
                    ),
                  );
                }
              },
        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      );
    },
  );
}
