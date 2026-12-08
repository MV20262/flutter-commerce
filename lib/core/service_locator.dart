import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../features/cart/application/cart_service.dart';
import '../features/cart/presentation/cart_view_model.dart';
import '../features/catalog/application/get_products_use_case.dart';
import '../features/catalog/domain/product_repository.dart';
import '../features/catalog/infrastructure/product_repository_impl.dart';
import '../features/catalog/infrastructure/remote/product_api.dart';
import '../features/catalog/presentation/products_view_model.dart';
import '../features/favorites/application/favorite_service.dart';
import '../features/favorites/infrastructure/favorite_dao.dart';
import '../features/favorites/infrastructure/favorite_repository_impl.dart';
import '../features/favorites/presentation/favorites_view_model.dart';
import '../features/iam/application/sign_in_use_case.dart';
import '../features/iam/domain/auth_repository.dart';
import '../features/iam/infrastructure/auth_repository_impl.dart';
import '../features/iam/infrastructure/remote/auth_api.dart';
import 'app_database.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  getIt.registerLazySingleton(
    http.Client.new,
    dispose: (client) => client.close(),
  );
  getIt.registerLazySingleton(AppDatabase.new);
  getIt.registerLazySingleton(() => AuthApi(getIt()));
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => SignInUseCase(getIt()));
  getIt.registerLazySingleton(() => ProductApi(getIt()));
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetProductsUseCase(getIt()));
  getIt.registerFactoryParam<ProductsViewModel, String, void>(
    (token, _) => ProductsViewModel(getIt(), token),
  );
  getIt.registerFactoryParam<FavoritesViewModel, String, void>(
    (owner, _) => FavoritesViewModel(
      FavoriteService(FavoriteRepositoryImpl(FavoriteDao(owner, getIt()))),
    ),
  );
  getIt.registerFactory(() => CartViewModel(CartService()));
}
