import '../domain/auth_repository.dart';
import '../domain/session.dart';
import 'remote/auth_api.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.api);
  final AuthApi api;

  @override
  Future<Session> signIn(String email, String password) async {
    final token = await api.signIn(email, password);
    return Session(email: email.toLowerCase(), token: token);
  }
}
