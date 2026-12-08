import 'package:material_ui/material_ui.dart';

import '../../core/service_locator.dart';
import '../cart/presentation/cart_page.dart';
import '../cart/presentation/cart_view_model.dart';
import '../catalog/presentation/products_page.dart';
import '../catalog/presentation/products_view_model.dart';
import '../favorites/presentation/favorites_page.dart';
import '../favorites/presentation/favorites_view_model.dart';
import '../iam/domain/session.dart';
import '../iam/presentation/login_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.session});
  final Session session;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late final products = getIt<ProductsViewModel>(param1: widget.session.token);
  late final favorites = getIt<FavoritesViewModel>(
    param1: widget.session.email,
  );
  final cart = getIt<CartViewModel>();
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    products.load();
    favorites.load();
  }

  @override
  void dispose() {
    products.dispose();
    favorites.dispose();
    cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(const ['Productos', 'Favoritos', 'Carrito'][selectedIndex]),
      actions: [
        IconButton(
          tooltip: 'Cerrar sesión',
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginPage()),
          ),
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: SafeArea(
      child: IndexedStack(
        index: selectedIndex,
        children: [
          ProductsPage(viewModel: products, favorites: favorites, cart: cart),
          FavoritesPage(viewModel: favorites),
          CartPage(viewModel: cart),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => setState(() => selectedIndex = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          label: 'Productos',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_outline),
          label: 'Favoritos',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_cart_outlined),
          label: 'Carrito',
        ),
      ],
    ),
  );
}
