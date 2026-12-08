import 'package:material_ui/material_ui.dart';

import '../../../core/service_locator.dart';
import '../../main/main_page.dart';
import '../application/sign_in_use_case.dart';
import '../domain/auth_repository.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool isHidden = true;
  bool isLoading = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    if (isLoading || !(formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final session = await getIt<SignInUseCase>().execute(
        email.text,
        password.text,
      );
      if (!mounted) return;
      password.clear();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainPage(session: session)),
      );
    } on InvalidCredentials {
      if (mounted) {
        setState(() => error = 'El correo o la contraseña son incorrectos.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'No se pudo iniciar sesión. Inténtalo nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PetShop')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: AspectRatio(
                  aspectRatio: 2,
                  child: Image.asset(
                    'assets/images/branding.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Inicia sesión',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              AutofillGroup(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      TextFormField(
                        controller: email,
                        enabled: !isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Correo'),
                        validator: (value) =>
                            SignInUseCase.isValidEmail(value ?? '')
                            ? null
                            : 'Ingresa un correo válido.',
                      ),
                      TextFormField(
                        controller: password,
                        enabled: !isLoading,
                        obscureText: isHidden,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => signIn(),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          suffixIcon: IconButton(
                            tooltip: isHidden
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            onPressed: () =>
                                setState(() => isHidden = !isHidden),
                            icon: Icon(
                              isHidden
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? 'Ingresa tu contraseña.'
                            : null,
                      ),
                      if (error case final message?)
                        Text(
                          message,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      if (isLoading) const LinearProgressIndicator(),
                      FilledButton(
                        onPressed: isLoading ? null : signIn,
                        child: const Text('Entrar'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
