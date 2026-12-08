import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/remote_image.dart';
import '../domain/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.action,
    this.onOpen,
  });
  final Product product;
  final Widget action;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: onOpen,
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 90,
            child: RemoteImage(product.imageUrl, fit: BoxFit.contain),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(product.priceLabel),
                ],
              ),
            ),
          ),
          action,
        ],
      ),
    ),
  );
}
