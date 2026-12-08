import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/pet_shop_endpoint.dart';
import 'product_dto.dart';

class ProductApi {
  const ProductApi(this.client);
  final http.Client client;

  Future<List<ProductDto>> getProducts(String token) async {
    final response = await client
        .get(
          petShopUri('/api/products'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return (json['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(ProductDto.fromJson)
        .toList();
  }
}
