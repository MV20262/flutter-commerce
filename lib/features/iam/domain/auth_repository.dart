import 'session.dart';

abstract interface class AuthRepository {
  Future<Session> signIn(String email, String password);
}

class InvalidCredentials implements Exception {
  const InvalidCredentials();
}
