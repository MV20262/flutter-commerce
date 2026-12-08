import 'package:material_ui/material_ui.dart';

class QuantityControl extends StatelessWidget {
  const QuantityControl({
    super.key,
    required this.quantity,
    this.onDecrease,
    this.onIncrease,
  });
  final int quantity;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Disminuir cantidad',
        onPressed: onDecrease,
        icon: const Icon(Icons.remove),
      ),
      Text('$quantity', semanticsLabel: 'Cantidad: $quantity'),
      IconButton(
        tooltip: 'Aumentar cantidad',
        onPressed: onIncrease,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}
