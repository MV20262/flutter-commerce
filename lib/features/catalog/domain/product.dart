import 'dart:math';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.description,
    required this.imageUrl,
    required this.stock,
  });

  final int id;
  final String name;
  final int priceCents;
  final String description;
  final String? imageUrl;
  final int stock;

  int availableAfter(int quantity) => max(0, stock - quantity);

  String get priceLabel => formatPrice(priceCents);
}

String formatPrice(int cents) => (cents / 100).toStringAsFixed(2);
