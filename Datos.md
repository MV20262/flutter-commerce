# PetShop

## [ARCH-01] DDD · BOUNDED CONTEXTS · CAPAS · GETIT

La app reside en `lib/features/`. `iam` gestiona acceso y sesión mediante `SignInUseCase`, `AuthRepositoryImpl` y `AuthApi`. `catalog` obtiene productos con `GetProductsUseCase`, `ProductRepositoryImpl`, `ProductApi` y `ProductDto`. `favorites` tiene contrato, servicio, DAO SQLite y vistas. `cart` usa el caso de uso `CartService`, el registro `CartLine` y un modelo de vista que notifica cambios. El carrito vive en memoria por sesión.

`lib/core/service_locator.dart`, `setupDependencies`, registra contratos y adaptadores. Hay una instancia de `AppDatabase` y un cliente HTTP. Para cada sesión se crea `ProductsViewModel` con el token, `FavoritesViewModel` con el correo y un `CartViewModel` vacío. Verifica cerrar sesión y entrar con otra cuenta al cambiar el alcance de estas instancias.

## [API-01] CONFIGURACIÓN · BASE URL · GET · BEARER

`lib/core/pet_shop_endpoint.dart`, `petShopUri`, centraliza el host y recibe la ruta. `lib/features/catalog/infrastructure/remote/product_api.dart`, `ProductApi.getProducts`, usa `GET /api/products`, acepta JSON y envía `Authorization: Bearer <token>`. El API permite consultar productos públicamente. Si adaptas la app a un catálogo privado, conserva el encabezado al añadir nuevas operaciones y úsalo solo con el host de autenticación autorizado. HTTP 200 se mapea desde `results`; los demás códigos activan el mensaje de error y Reintentar. [Swagger de PetShop](https://petapi-591531460223.us-central1.run.app/api-docs/)

## [API-02] POST · LOGIN · BODY JSON · CÓDIGOS HTTP

`lib/features/iam/infrastructure/remote/auth_api.dart`, `AuthApi.signIn`, usa `POST /api/users/login`. El cuerpo se crea con `jsonEncode({'email': email, 'password': password})` y el tipo es `application/json`. Lee `token` de la respuesta HTTP 200. Si el token falta, la respuesta se trata como error de servicio. Los códigos 400, 401 y 403 se traducen a `InvalidCredentials`. Un error de red, timeout u otra respuesta muestra el mensaje de reintento. Para un backend con un token anidado, adapta el acceso en `AuthApi.signIn` y verifica el encabezado emitido por `ProductApi.getProducts`. El test cubre el body, el manejo de 400 y el encabezado.

## [AUTH-01] LOGIN · FORMULARIO · TEXTFORMFIELD · CONTRASEÑA OCULTA

`lib/features/iam/presentation/login_page.dart`, `_LoginPageState`, posee el `Form` y dos `TextFormField` con controladores. `TextFormField` incorpora `validator` al comportamiento de `TextField`. `SignInUseCase.isValidEmail` comprueba la sintaxis. `obscureText` usa `isHidden` y el ícono alterna su valor. El botón y el teclado llaman `signIn`, que valida el formulario y evita solicitudes duplicadas mientras carga. La contraseña se envía tal como se ingresó y el controlador se limpia al acceder. Usa la cuenta provista por el servicio PetShop. Prueba campos vacíos, un correo válido con contraseña errónea y una cuenta habilitada. Verifica que el detalle de errores del servidor no aparezca en pantalla.

## [AUTH-02] SESSION · NAVEGACIÓN · CERRAR SESIÓN

`AuthRepositoryImpl.signIn` construye `Session` con correo normalizado para el propietario local y token en memoria. Después del acceso, `_LoginPageState.signIn` llama `Navigator.pushReplacement` hacia `MainPage(session: session)`. El ícono Cerrar sesión en `lib/features/main/main_page.dart` reemplaza Home por `LoginPage` y libera los modelos de la sesión. El carrito se vacía al cerrar sesión y los favoritos siguen disponibles para la misma cuenta. El servidor gestiona las credenciales. Si el curso aprovisionó una contraseña a partir del nombre, usa la contraseña asignada al iniciar sesión.

## [JSON-01] RESULTADOS · MAPEOS · AGREGAR O ELIMINAR ATRIBUTO

`lib/features/catalog/infrastructure/remote/product_dto.dart`, `ProductDto.toDomain`, transforma `title` en `name`, `image` en `imageUrl` y convierte el precio a centavos con `((json['price'] as num) * 100).round()`. Carga una descripción opcional y toma stock 0 si falta. Si deseas mostrar `category`, añade el campo opcional a `Product` en `lib/features/catalog/domain/product.dart`, léelo en `ProductDto.toDomain`, inclúyelo en `ProductDto.toJson` y muéstralo en `ProductCard.build` o `ProductDetailPage`. El DTO también lee el JSON guardado como favorito. Para eliminar un campo, retira su uso visual y en reglas, ambos mapeos y el campo de la entidad. Prueba un producto remoto y un favorito guardado con la versión anterior. Los precios se muestran con dos decimales. El contrato de productos no incluye código de moneda.

## [UI-01] PRODUCTOS · LISTVIEW · CARD · IMAGEN · PRECIO

`ProductsPage` en `lib/features/catalog/presentation/products_page.dart` usa `ListenableBuilder` sobre `ProductsViewModel` y construye el listado con `ProductCard`. La tarjeta en `lib/features/catalog/presentation/product_card.dart` recibe el producto, un botón de favorito y el callback de detalle. `RemoteImage` conserva el espacio de la imagen cuando no está disponible. Edita `ProductCard.build` para cambiar los campos visibles y verifica el listado, favoritos y navegación.

## [NAV-01] NAVIGATOR PUSH · DETALLE POR ENTIDAD O POR ID

`ProductsPage` llama `Navigator.of(context).push(MaterialPageRoute(...))` pasando `ProductDetailPage(product: product, favorites: favorites, cart: cart)`. En `lib/features/catalog/presentation/product_detail_page.dart`, `_ProductDetailPageState` usa la entidad para mostrar imagen, nombre, precio, descripción, stock y cantidad. Para refrescar el detalle por identificador, agrega a `ProductApi` un GET a `petShopUri('/api/products/$id')`, mapea el objeto raíz con `ProductDto.fromJson` y expón un método por ID en `ProductRepository` y su implementación. Invócalo desde un caso de uso al abrir el detalle y usa la entidad del servidor para las cantidades. Maneja 404 con un estado de producto no disponible. Prueba un ID válido, un error 404 y el retorno de Navigator.

## [NAV-02] HOME · PESTAÑAS · NAVIGATIONBAR

`_MainPageState.build` usa `NavigationBar` e `IndexedStack` para Productos, Favoritos y Carrito. `selectedIndex` alimenta ambos widgets y el título del AppBar. Cambia conjuntamente destinos, hijos y títulos al reordenarlos. Verifica que el carrito conserve su contenido al cambiar de pestaña.

## [DB-01] SQLITE · CREAR TABLA · INSERTAR · CONSULTAR · DUPLICADOS

`lib/core/app_database.dart`, `AppDatabase._openDatabase`, abre `commerce.db` y crea `favorites(owner TEXT NOT NULL, id TEXT NOT NULL, payload TEXT NOT NULL, PRIMARY KEY (owner, id))`. `FavoriteDao.getFavorites` filtra por `owner` y ordena por `rowid DESC`. `FavoriteDao.toggleFavorite` comprueba la combinación de propietario e ID e inserta o borra en una sola transacción. La clave compuesta admite el mismo producto en dos cuentas y evita duplicados por cuenta. `FavoriteRepositoryImpl` usa `ProductDto` para persistir el producto completo.

## [DB-02] ACTUALIZAR · ELIMINAR · MODIFICAR TABLA · DISMISSIBLE

`FavoriteDao.removeFavorite` en `lib/features/favorites/infrastructure/favorite_dao.dart` usa `where: 'owner = ? AND id = ?', whereArgs: [owner, id]`. Una actualización del JSON usaría `await db.update('favorites', {'payload': payload}, where: 'owner = ? AND id = ?', whereArgs: [owner, id]);`. Para una columna nueva, aumenta la versión de `AppDatabase._openDatabase`, ajusta el CREATE y agrega un `onUpgrade` con una sentencia como `ALTER TABLE favorites ADD COLUMN note TEXT`. Comprueba que se mantengan los favoritos de una instalación existente.

`FavoritesPage` en `lib/features/favorites/presentation/favorites_page.dart` llama a `FavoritesViewModel.remove` desde el botón o desde `Dismissible.confirmDismiss`. El gesto devuelve `false` y se retira la fila desde la lista recargada de SQLite. Conserva `ValueKey(item.id)` y el filtro por propietario. Prueba agregar desde el detalle, desmarcar desde el catálogo, guardar de nuevo y eliminar por cada control.

## [CART-01] AGREGAR · CONSOLIDAR · STOCK · INCREMENTAR

`lib/features/cart/application/cart_service.dart`, `CartService.add`, usa un mapa por ID. `availableQuantity` calcula el stock menos las unidades que ya están en el carrito. `add` rechaza cantidades menores a 1 o mayores al disponible y consolida las unidades válidas en un solo `CartLine`. `ProductDetailPage` deshabilita Agregar cuando el disponible es 0. Ambas pantallas usan `QuantityControl` en `lib/features/cart/presentation/quantity_control.dart`. Prueba agregar el mismo ID desde el detalle dos veces y presionar más hasta agotar el stock.

## [CART-02] DISMINUIR · ELIMINAR · SUBTOTAL · TOTAL · ESTADO

`CartService.decrease` conserva un mínimo de 1. `CartService.remove` elimina la línea. `lib/features/cart/domain/cart_line.dart`, `CartLine.subtotalCents`, multiplica precio unitario por cantidad. `CartService.totalCents` suma subtotales en enteros. `CartViewModel` notifica después de operaciones exitosas y `CartPage` en `lib/features/cart/presentation/cart_page.dart` vuelve a pintar cantidades, subtotales y total desde el modelo. Si cambias la escala monetaria, ajusta `ProductDto` y `formatPrice` en el dominio de catálogo. Prueba 2 unidades de 18.99 más una de 10.99 y verifica un total de 48.97.

## [CART-03] PERSISTENCIA OPCIONAL DEL CARRITO

Para persistir el carrito, abre una versión nueva de `AppDatabase` y crea una tabla con propietario e ID como clave primaria, `payload` para los datos de `ProductDto` y `quantity INTEGER NOT NULL CHECK(quantity > 0)`. Implementa el adaptador SQLite en una carpeta infrastructure bajo `lib/features/cart/` con consultas filtradas por correo. Carga las filas en el inicio de `MainPage`, reconstruye cada `Product` y usa `CartService.add` para reaplicar la regla de stock. Si el stock cambió, usa el catálogo actualizado para ajustar la cantidad antes de restaurar. Persiste el estado resultante de cada operación en una transacción y actualiza la vista después de que se confirme la escritura. Verifica reinicio, eliminación y separación de cuentas.

## [APP-01] BRANDING · CAMBIAR NOMBRE · ÍCONO · TEMA

`LoginPage` usa `assets/images/branding.png`. Cambia el título de `lib/main.dart` y `LoginPage`, el label en `android/app/src/main/AndroidManifest.xml` y ambas claves de nombre en `ios/Runner/Info.plist`. Para regenerar iconos cambia `assets/icons/icon.png` y ejecuta `dart run flutter_launcher_icons`. Los colores de Material 3 están en `lib/core/theme.dart`. Comprueba portada, icono instalado y modo oscuro.

## [BUILD-01] FLUTTER RUN · TEST · BUILD APK · CLEAN

Ejecuta con Flutter 3.50 y Android SDK desde esta carpeta.

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
flutter build apk --debug
flutter clean
```

Inicia sesión con una cuenta habilitada en PetShop. El APK generado queda en `build/app/outputs/flutter-apk/app-debug.apk` hasta limpiar. Para iOS usa macOS, Xcode y `flutter build ios --no-codesign`. Si los productos funcionan desde un navegador pero la app permanece en Login, verifica el correo y el servicio de autenticación.
