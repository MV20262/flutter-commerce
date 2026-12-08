import '../../domain/product.dart';

class ProductDto {
  const ProductDto.fromJson(this.json);
  final Map<String, dynamic> json;

  Product toDomain() => Product(
    id: (json['id'] as num).toInt(),
    name: json['title'] as String,
    priceCents: ((json['price'] as num) * 100).round(),
    description: json['description'] as String? ?? 'Descripción no disponible.',
    imageUrl: json['image'] as String?,
    stock: (json['stock'] as num?)?.toInt() ?? 0,
  );

  static Map<String, Object?> toJson(Product product) => {
    'id': product.id,
    'title': product.name,
    'price': product.priceCents / 100,
    'description': product.description,
    'image': product.imageUrl,
    'stock': product.stock,
  };
}
