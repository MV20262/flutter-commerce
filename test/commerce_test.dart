import 'dart:convert';

import 'package:flutter_commerce/features/cart/application/cart_service.dart';
import 'package:flutter_commerce/features/catalog/domain/product.dart';
import 'package:flutter_commerce/features/catalog/infrastructure/remote/product_api.dart';
import 'package:flutter_commerce/features/iam/application/sign_in_use_case.dart';
import 'package:flutter_commerce/features/iam/domain/auth_repository.dart';
import 'package:flutter_commerce/features/iam/infrastructure/auth_repository_impl.dart';
import 'package:flutter_commerce/features/iam/infrastructure/remote/auth_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('login uses JSON and products pass the session token', () async {
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        expect(request.url.path, '/api/users/login');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'email': 'Student@upc.edu.pe',
          'password': 'practice',
        });
        return http.Response('{"token":"test-token"}', 200);
      }
      expect(request.url.path, '/api/products');
      expect(request.headers['authorization'], 'Bearer test-token');
      return http.Response(
        '{"results":[{"id":1,"title":"Food","price":18.99,"stock":3}]}',
        200,
      );
    });
    final service = SignInUseCase(AuthRepositoryImpl(AuthApi(client)));
    final session = await service.execute(' Student@upc.edu.pe ', 'practice');
    expect(session.email, 'student@upc.edu.pe');
    final products = await ProductApi(client).getProducts(session.token);
    expect(products.single.toDomain().priceCents, 1899);
  });

  test(
    'bad form skips HTTP and a rejected login reports invalid credentials',
    () async {
      var sent = false;
      final client = MockClient((_) async {
        sent = true;
        return http.Response('{"message":"Invalid credentials"}', 400);
      });
      final service = SignInUseCase(AuthRepositoryImpl(AuthApi(client)));
      expect(
        () => service.execute('bad', 'practice'),
        throwsA(isA<InvalidCredentials>()),
      );
      expect(sent, isFalse);
      await expectLater(
        service.execute('student@upc.edu.pe', 'wrong'),
        throwsA(isA<InvalidCredentials>()),
      );
      expect(sent, isTrue);
    },
  );

  test(
    'cart consolidates, validates stock, totals in cents and removes lines',
    () {
      const product = Product(
        id: 1,
        name: 'Food',
        priceCents: 1899,
        description: '',
        imageUrl: null,
        stock: 3,
      );
      const other = Product(
        id: 2,
        name: 'Toy',
        priceCents: 1099,
        description: '',
        imageUrl: null,
        stock: 1,
      );
      final cart = CartService();
      expect(cart.add(product, 0), isFalse);
      expect(cart.add(product, 2), isTrue);
      expect(cart.add(product, 1), isTrue);
      expect(cart.quantityOf(product.id), 3);
      expect(cart.availableQuantity(product), 0);
      expect(cart.add(product, 1), isFalse);
      expect(cart.lines.single.subtotalCents, 5697);
      expect(cart.add(other, 1), isTrue);
      expect(cart.totalCents, 6796);
      expect(cart.decrease(product.id), isTrue);
      expect(cart.totalCents, 4897);
      expect(cart.decrease(other.id), isFalse);
      expect(cart.remove(other.id), isTrue);
      expect(cart.remove(product.id), isTrue);
      expect(cart.totalCents, 0);
    },
  );
}
