import '../domain/auth_repository.dart';
import '../domain/session.dart';

class SignInUseCase {
  const SignInUseCase(this.repository);
  final AuthRepository repository;

  static bool isValidEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());

  Future<Session> execute(String email, String password) {
    if (!isValidEmail(email) || password.trim().isEmpty) {
      throw const InvalidCredentials();
    }
    return repository.signIn(email.trim(), password);
  }
}
