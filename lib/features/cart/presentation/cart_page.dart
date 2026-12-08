import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/remote_image.dart';
import '../../../core/widgets/status_panel.dart';
import '../../catalog/domain/product.dart';
import 'cart_view_model.dart';
import 'quantity_control.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key, required this.viewModel});
  final CartViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, child) {
      final lines = viewModel.lines;
      return Column(
        children: [
          Expanded(
            child: lines.isEmpty
                ? const StatusPanel('El carrito está vacío.')
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: lines.length,
                    itemBuilder: (context, index) {
                      final line = lines[index];
                      final product = line.product;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                spacing: 12,
                                children: [
                                  SizedBox(
                                    width: 64,
                                    height: 64,
                                    child: RemoteImage(
                                      product.imageUrl,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                        Text(
                                          product.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        Text(
                                          'Precio unitario: ${product.priceLabel}',
                                        ),
                                        Text(
                                          'Subtotal: ${formatPrice(line.subtotalCents)}',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  QuantityControl(
                                    quantity: line.quantity,
                                    onDecrease: line.quantity > 1
                                        ? () => viewModel.decrease(product.id)
                                        : null,
                                    onIncrease:
                                        viewModel.availableQuantity(product) > 0
                                        ? () => viewModel.add(product, 1)
                                        : null,
                                  ),
                                  IconButton(
                                    tooltip: 'Eliminar del carrito',
                                    onPressed: () =>
                                        viewModel.remove(product.id),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total: ${formatPrice(viewModel.totalCents)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
        ],
      );
    },
  );
}
