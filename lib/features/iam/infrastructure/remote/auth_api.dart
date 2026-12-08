import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/pet_shop_endpoint.dart';
import '../../domain/auth_repository.dart';

class AuthApi {
  const AuthApi(this.client);
  final http.Client client;

  Future<String> signIn(String email, String password) async {
    final response = await client
        .post(
          petShopUri('/api/users/login'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 400 ||
        response.statusCode == 401 ||
        response.statusCode == 403) {
      throw const InvalidCredentials();
    }
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final token = json['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('Token ausente');
    }
    return token;
  }
}
