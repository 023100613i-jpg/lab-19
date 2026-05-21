Autenticación de Firebase: Iniciar sesión social y sesión persistente
Sincronización Nube ↔ Local (Firestore ↔ Drift)
Google Sign-In · Apple Sign-In · Security Rules · SyncService · Offline-First
Docentes: Mg. Luis Álvaro Monzón Condori
Mg. Yover Collantes Valer

Duración: 2h Laboratorio 15 + 2h Laboratorio 16

Prerequisito: Labs 09 – 13 completados
Ciclo VII | Grupos A y B | 2026-I
Entregable: Código + Tests + Security
Rules
1. Introducción: Migración de la API FakeStore a Firebase
En los Labs 09 al 13, el proyecto Artesanías Andinas utilizó la API FakeStore como backend de
demostración y flutter_secure_storage para persistir el token manualmente. En los Laboratorios 15 y 16,

migramos a Firebase: Google/Apple Sign-In reemplazan al formulario de correo electrónico/contraseña, y

authStateChanges() Stream de Firebase reemplaza al SecureStorageService para la gestión del JWT
— Firebase lo renueva automáticamente cada hora sin código adicional.

Aspecto Labs 09 – 13 (base) Labs 15 – 16 (Firebase)
Autenticación FakeStore API +
email/password
Firebase Auth + Google / Apple Sign-
In
Persistencia de
sesión
flutter_secure_storage
(manual)
Firebase SDK: Keychain/Keystore
automático
Token JWT Gestionado manualmente Firebase renueva cada 1 hora
automáticamente
BD de productos FakeStore API REST Cloud Firestore con Security Rules
Sincronización
datos
sync_queue local (Lab 11) Drift ↔ Firestore bidireccional
(SyncService)
Seguridad de
datos
Validación en cliente Firestore Security Rules en el servidor
Favoritos en nube Solo en Drift local Drift + Firestore subcolección
/users/{uid}/favorites
2. Objetivos de los Laboratorios
Lab 15 — Firebase Auth: Login Social y Sesión Persistente
✔ Configurar Firebase en el proyecto con FlutterFire CLI.
✔ Implementar Google Sign-In completo con el flujo OAuth 2.0 + PKCE.
✔ Implementar Apple Sign-In con nonce SHA-256 (obligatorio en iOS).
✔ Conectar Firebase authStateChanges() con Riverpod (StreamProvider).
✔ Implementar GoRouter con guard reactivo basado en isAuthenticatedProvider.
✔ Verificar que la sesión persiste al cerrar y reabrir la app.
Lab 16 — Sincronización Cloud ↔ Local (Firestore ↔ Drift)
✔ Implementar SyncService: Firestore → Drift (productos) y Drift → Firestore
(favoritos).
✔ Extender ProductModel con fromFirestore() y toDriftCompanion().
✔ Actualizar FavoriteRepositoryImpl para sincronizar con Firestore en background.
✔ Procesar la sync_queue de Drift al recuperar conectividad (Lab 11 + Lab 16).
✔ Publicar y verificar las Firestore Security Rules del proyecto.
✔ Ejecutar y aprobar los 20+ tests unitarios del Lab 15/16.
Archivos nuevos/modificados en Labs 15 y 16
pubspec.yaml → firebase_core, firebase_auth, cloud_firestore, google_sign_in,
sign_in_with_apple
lib/core/providers/firebase_providers.dart → firebaseAuthProvider, authStateProvider,
isAuthenticatedProvider
lib/features/auth/data/datasources/firebase_auth_datasource.dart → Google + Apple
Sign-In
lib/features/auth/data/repositories/firebase_auth_repository_impl.dart
lib/features/auth/domain/entities/firebase_user_entity.dart
lib/features/auth/domain/usecases/firebase_auth_usecases.dart
lib/features/auth/presentation/controllers/auth_controller.dart → Firebase
lib/features/auth/presentation/pages/login_page.dart → botones Google + Apple
lib/core/router/app_router.dart → guard reactivo Firebase
lib/core/sync/sync_service.dart → SyncService (Lab 16)
lib/features/products/data/models/product_firestore_model.dart → fromFirestore()
lib/features/products/data/repositories/product_repository_impl.dart → Firestore
lib/features/favorites/data/repositories/favorite_repository_impl.dart → cloud sync
lib/core/di/injection_container.dart → Firebase + SyncService

firestore/firestore.rules → Reglas de seguridad completas

test/features/auth/firebase_auth_test.dart → 20+ pruebas

LABORATORIO 15 — Firebase Auth: Iniciar sesión social y sesión persistente
1
Configurar Firebase con FlutterFire CLI
Ejecutar desde la raíz del proyecto:
Terminal — configuración Firebase
# 1. Instalar FlutterFire CLI (una sola vez)
dart pub global activate flutterfire_cli
# 2. Conectar con el proyecto Firebase (seguir las instrucciones)
flutterfire configure
# → Seleccionar el proyecto "artesanias-andinas-uac"
# → Genera: lib/firebase_options.dart (NO modificar manualmente)
# → Genera: android/app/google-services.json
# → Genera: ios/Runner/GoogleService-Info.plist
# 3. Actualizar dependencias
flutter pub get
# 4. Verificar que no hay conflictos
flutter pub outdated
2 Actualizar main.dart para inicializar Firebase^
main.dart — inicialización Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // generado por FlutterFire CLI
void main() async {
WidgetsFlutterBinding.ensureInitialized();
// ⭐ Firebase debe inicializarse ANTES de runApp()
await Firebase.initializeApp(
options: DefaultFirebaseOptions.currentPlatform,
);
await di.init(); // injection_container.dart
runApp(const ProviderScope(child: ArtesaniasApp()));
}
3
Copiar firebase_providers.dart al proyecto
Crear: lib/core/providers/firebase_providers.dart con el código provisto.
Este archivo centraliza los 6 proveedores de Firebase Auth en Riverpod. El más importante es

authStateProvider: un StreamProvider<User?> que escucha authStateChanges() de Firebase.

Cuando el usuario inicia o cierra sesión, este Stream se emite automáticamente y todos los proveedores

derivados se actualizan en cascada:

firebase_providers.dart — providers esenciales
// lib/core/providers/firebase_providers.dart — providers clave
// 1. Singleton de FirebaseAuth
final firebaseAuthProvider = Provider<FirebaseAuth>(
(ref) => FirebaseAuth.instance,
);
// 2. ⭐ Stream reactivo — el corazón del Lab 15
// Emite User? al iniciar sesión, null al cerrar
// Firebase persiste el token en Keychain/Keystore automáticamente
final authStateProvider = StreamProvider<User?>(
(ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);
// 3. Derivado: ¿hay sesión activa?
final isAuthenticatedProvider = Provider<bool>(
(ref) => ref.watch(authStateProvider).valueOrNull != null,
);
Por qué authStateChanges() reemplaza al SecureStorageService del Lab 12
Lab 12: el token JWT se guardaba en flutter_secure_storage manualmente.
Al abrir la app: leer token → verificar → crear AuthEntity.
Lab 15: Firebase SDK guarda el token en Keychain/Keystore internamente.
Al abrir la app: authStateChanges() emite User? automáticamente.
Firebase verifica y renueva el token sin código adicional.
Resultado: se eliminan 20+ líneas de código de gestión de sesión.
La sesión persiste entre reinicios sin ningún código adicional.
4
Implementar FirebaseAuthDataSource (Google + Apple Sign-In)
Copiar: lib/features/auth/data/datasources/firebase_auth_datasource.dart
El datasource implementa ambos proveedores con sus particularidades:

Aspecto Google Sign-In Apple Sign-In
Paquete google_sign_in: ^6.2.1 sign_in_with_apple: ^6.1.
Nonce requerido No Sí — SHA-256 contra replay attacks
Email garantizado Siempre disponible Puede ser un relay privado de Apple
Aspecto Google Sign-In Apple Sign-In
DisplayName Siempre disponible Solo en el PRIMER login
Obligatorio en iOS No Sí (si hay otros proveedores sociales)
Google Sign-In vs Apple Sign-In — diferencias en código
// Flujo Google Sign-In — 4 pasos en signInWithGoogle()
final googleUser = await _googleSignIn.signIn(); // 1. UI nativa
final googleAuth = await googleUser!.authentication; // 2. tokens OAuth
final credential = GoogleAuthProvider.credential( // 3. credencial Firebase
accessToken: googleAuth.accessToken,
idToken: googleAuth.idToken,
);
return await _auth.signInWithCredential(credential); // 4. JWT Firebase
// Flujo Apple Sign-In — nonce SHA-256 obligatorio
final rawNonce = _generateNonce(); // 1. aleatorio
final hashedNonce = _sha256ofString(rawNonce); // 2. SHA- 256
final appleCred = await SignInWithApple
.getAppleIDCredential(nonce: hashedNonce); // 3. UI Apple
final oauthCred = OAuthProvider("apple.com")
.credential(idToken: appleCred.identityToken,
rawNonce: rawNonce); // 4. credencial
return await _auth.signInWithCredential(oauthCred); // 5. JWT Firebase
5
Actualizar GoRouter con guard reactivo
Reemplazar: lib/core/router/app_router.dart con la versión del Lab 15.
GoRouter — guard reactivo basado en Firebase authStateChanges()
// El guard se ejecuta cada vez que authStateProvider cambia
redirect: (context, state) {
final isAuth = ref.read(isAuthenticatedProvider);
final isLoading = ref.read(authStateProvider).isLoading;
final isLogin = state.matchedLocation == "/login";
if (isLoading) return null; // Firebase verificando sesión
if (!isAuth && !isLogin) return "/login"; // sin sesión → login
if (isAuth && isLogin) return "/products"; // con sesión → products
return null;
},
// _AuthChangeNotifier convierte el Stream en Listenable para GoRouter
class _AuthChangeNotifier extends ChangeNotifier {
_AuthChangeNotifier(ProviderContainer ref) {
ref.listen(authStateProvider, (_, __) => notifyListeners());
}
}
6
Verificar el flujo completo de autenticación
Ejecutar la app y probar el ciclo completo:
Terminal — laboratorio de verificación 15

# 1. Ejecutar la app
flutter run
# 2. Verificar el flujo:
# a) App abre → authStateProvider emite null → GoRouter → /login
# b) Tocar "Continuar con Google" → pantalla de selección de cuenta
# c) Seleccionar cuenta → authStateProvider emite User != null
# d) GoRouter detecta cambio → navega a /products automáticamente
# e) Cerrar la app y reabrir → authStateProvider emite User (sesión
persistida)
# f) Tocar "Cerrar sesión" → authStateProvider emite null → /login
# 3. Ejecutar pruebas del Lab 15
flutter test test/features/auth/firebase_auth_test.dart -v
LABORATORIO 16 — Sincronización Cloud ↔ Local (Firestore ↔ Drift)
6.1 Estrategia de Sincronización Bidireccional
La sincronización Cloud ↔ Local implementa el patrón Cache-First + Write-Through: la aplicación SIEMPRE
lee de Drift (local) para responder instantáneamente, y sincronizar con Firestore en segundo plano. Al escribir

(agregar favorito), primero guarda en Drift (garantía offline) y luego sincroniza con Firestore. Si no hay
rojo, la sync_queue del Lab 11 retiene la operación hasta que se recupere la conexión.

Estrategia Cache-First + Write-Through en SyncService
// Flujo de datos — Lectura (Cache-First)
getProducts():
Drift.getCachedProducts() → regresar INMEDIATAMENTE
Firestore.products.get() en BACKGROUND → actual Drift
watchAllProducts() Stream emite → UI reactiva sin ref.watch() adicional
// Flujo de datos — Escritura (Write-Through + Offline Queue)
addFavorite(productId):
FavoritesDao.addFavorite() → Drift (garantía offline)
SyncQueueDao.enqueue(INSERT, favorite) → cola offline (Laboratorio 11)
SyncService.syncFavoriteToCloud() y ANTECEDENTES → Firestore
Si hay rojo: éxito, markDone() y sync_queue
Si no hay red: sync_queue procesará cuando se recupere la conexión
7
Implementar SyncService
Crear: lib/core/sync/sync_service.dart con el código provisto.
El SyncService es el componente central del Lab 16. Expone tres grupos de métodos:

Método Dirección Cuándo llamarlo
syncProductsFromCloud() Firestore → Drift Al abrir la app y en pull-to-refresh
listenToProductChanges() Firestore → Drift
(tiempo real)
Para apps con precios/stock en
tiempo real
syncFavoriteToCloud() Drift → Firestore Después de addFavorite() en el
repositorio
removeFavoriteFromCloud() Drift → Firestore Después de removeFavorite() en
el repositorio
syncFavoritesFromCloud() Firestore → Drift Al iniciar sesión en un dispositivo
nuevo
_processSyncQueue() sync_queue →
Firestore
Automáticamente al recuperar
conectividad
8
Extender ProductModel con fromFirestore()
Crear: lib/features/products/data/models/product_firestore_model.dart
El Lab 09 definió ProductModel para JSON de FakeStore API. En el Lab 16 se extiende sin modificar el

archivo original:

product_firestore_model.dart — extensión sin modificar el original
// Extensión de ProductModel — no modifica el archivo original del Lab 09
extension ProductModelFirestore on ProductModel {
// Firestore DocumentSnapshot → ProductModel
static ProductModel fromFirestore(DocumentSnapshot doc) {
final data = doc.data() as Map<String, dynamic>;
return ProductModel(
id: int.tryParse(doc.id) ?? (data["id"] as num?)?.toInt() ?? 0,
name: data["name"] as String? ?? "",
price: (data["price"] as num?)?.toDouble() ?? 0.0,
category: data["category"] as String? ?? "otro",
// ... otros campos
);
}
// ProductModel → Companion de Drift (para guardar en SQLite)
ProductsCompanion toDriftCompanion() => ProductsCompanion.insert(
id: Value(id),
name: name,
price: price,
cachedAt: DateTime.now().millisecondsSinceEpoch,
// ...
);
}
9
Publicar las Firestore Security Rules
En Firebase Console → Firestore → Rules → Publicar el archivo firestore.rules
provisto.
Las Reglas de Seguridad del proyecto protegen todas las colecciones según el principio de mínimo privilegio:

firestore.rules — reglas completas para Artesanías Andinas
rules_version = "2";
service cloud.firestore {
match /databases/{database}/documents {
// ── Funciones helper ─────────────────────────────────────────
function isAuthenticated() { return request.auth != null; }
function isOwner(uid) { return request.auth.uid == uid; }
function hasRole(role) {
return isAuthenticated()
&& request.auth.token.get("role","") == role;
}
// ── products: leer=autenticado, crear=artesano, eliminar=admin
match /products/{productId} {
allow read: if isAuthenticated();
allow create: if hasRole("artisan")
&& request.resource.data.artisanId == request.auth.uid
&& request.resource.data.price > 0;
allow update: if isAuthenticated()
&& (resource.data.artisanId == request.auth.uid
|| hasRole("admin"));
allow delete: if hasRole("admin");
}
// ── favorites: solo el propietario
match /users/{userId}/favorites/{productId} {
allow read, write: if isOwner(userId);
}
// ── orders: email verificado para crear, nadie modifica
match /orders/{orderId} {
allow read: if isAuthenticated()
&& (request.auth.uid == resource.data.buyerId
|| request.auth.uid == resource.data.artisanId);
allow create: if isAuthenticated()
&& request.auth.token.email_verified == true
&& request.resource.data.buyerId == request.auth.uid;
allow update, delete: if false; // solo Cloud Functions
}
}
}
10
Ejecutar las pruebas del Lab 16
Las pruebas verifican la entidad Firebase, SyncResult y la cadena Drift +
sync_queue.
Terminal — 20 pruebas del Lab 15/
# Ejecutar TODAS las pruebas de los Labs 15 y 16
flutter test test/features/auth/firebase_auth_test.dart -v
# Resultado esperado — 20 tests:
# ✓ FirebaseUserEntity (6 tests)
# ✓ isAuthenticated = true cuando hay uid e idToken
# ✓ isAuthenticated = false cuando uid vacío
# ✓ firstName extrae el primer nombre
# ✓ copyWith modifica solo los campos especificados
# ✓ props incluye 7 campos
# ✓ dos entidades iguales son iguales (Equatable)
# ✓ AuthProvider (3 tests)
✓ SyncResult (4 pruebas)
✓ éxito con sincronizado > 0 no es vacío
✓ empty() tiene success=true y synchronized=
✓ falla tiene exito=false y mensaje
✓ toString describe el resultado
✓ Drift + SyncQueue — integración Lab 11 + Lab 16 (5 pruebas)
✓ addFavorite encola INSERT en sync_queue
✓ eliminarEncola favorita BORRAR
✓ markDone elimina pendientes
✓ incrementaRetry incrementa el contador
✓ watchPendingCount emite el número de pendientes
✓ MockSyncService (3 pruebas)
¡Todas las pruebas superadas! ✅
7. Actividad de Extensión: Reseñas en Tiempo Real
Actividad individual — entrega en la siguiente sesión
El cliente pide: "Los compradores deben poder calificar productos con 1- 5
estrellas y dejar un comentario. Las reseñas se deben ver en tiempo real."
Tarea 1 — Firestore Security Rules:
Verificar que la regla de /products/{productId}/reviews/{reviewId}
ya está en el archivo firestore.rules provisto.
Publicarla en Firebase Console y probar con el emulador.
Tarea 2 — ProductReviewModel (nueva colección Firestore):
Crear lib/features/products/data/models/product_review_model.dart
con los campos: rating (int 1-5), comment (String), authorId,
authorName, createdAt (Timestamp).
Tarea 3 — ReviewsDataSource (Firestore):
Crear un datasource que use Stream de Firestore para reseñas en tiempo real.
Implementar addReview() que verifica: reviewId == uid (una por usuario).
Tarea 4 — ReviewsController (Riverpod StreamProvider):
Usar StreamProvider.family<List<Review>, String>(
(ref, productId) => dataSource.watchReviews(productId)
);
El Stream emite automáticamente cuando alguien agrega una reseña.
Tarea 5 — Pruebas:
2 tests de ProductReviewModel (validación de rating 1-5)
1 test de la Security Rule (emulador de Firestore)
8. Criterios de Evaluación
Criterio Descripción Puntos
Firebase inicializado Firebase.initializeApp() en main.dart,
firebase_options.dart generado
2 pts
Google Sign-In Flujo completo con GoogleAuthProvider.credential()
funcionando
4 pts
Apple Sign-In Flujo con nonce SHA-256 (solo iOS) funcionando 3 pts
Criterio Descripción Puntos

authStateProvider StreamProvider conectó a authStateChanges() —
la sesión persiste

3 pts
GoRouter guard Redirección automática login↔products basada en
isAuthenticatedProvider

2 pts

Productos SyncService

syncProductsFromCloud() descarga Firestore →
guarda en Drift
3 pts
SyncService
favoritos

addFavorite sincroniza a /users/{uid}/favorites en
Firestore
3 pts
Reglas de seguridad 5 colecciones protegidas: productos, usuarios, favoritos,
pedidos, reseñas

3 pts
20 pruebas pasando flutter test --cobertura, incluye integración Drift +
sync_queue

2 pts
Actividad de
extensión

Reviews en tiempo real con StreamProvider.family 9 pts
(EXTRA)
9. Referencias Bibliográficas
Authgear. (2026). Cómo funciona OAuth 2.0: Flujos de autorización, tokens y PKCE.
https://www.authgear.com/post/what-is-oauth-2-0-and-how-it-works

Blog de Back4App. (12 de diciembre de 2025). Firebase BaaS — Backend como servicio: Guía y alternativas.
https://blog.back4app.com/backend-as-a-service-firebase/

CodeWithAndrea. (2021). Arquitectura inicial para aplicaciones Flutter y Firebase usando Riverpod.
https://codewithandrea.com/videos/starter-architecture-flutter-firebase/

Documentación de Firebase. (2025). Identidad federada e inicio de sesión social.
https://firebase.google.com/docs/auth/flutter/federated-auth

Documentación de Firebase. (2025). Primeros pasos con las reglas de seguridad de Cloud Firestore.
https://firebase.google.com/docs/firestore/security/get-started

Documentación de Firebase. (2025). Reglas de seguridad y autenticación de Firebase.
https://firebase.google.com/docs/rules/rules-and-auth

Henry, JA (27 de octubre de 2025). Firebase + Riverpod 3.0: La forma más sencilla de crear aplicaciones Flutter en 2025. Medium.
https://medium.com/@alaxhenry0121/firebase-riverpod-3-0-the-easiest-way-to-build-flutter-apps-in-2025-b8250e7d

Equipo de investigación de MoldStud. (20 de junio de 2025). Consejos esenciales sobre el lenguaje de las reglas de seguridad de Firestore para nuevos desarrolladores de Firebase .
https://moldstud.com/articles/p-essential-firestore-security-rules-language-tips-for-new-firebase-developers

Palukuru, P. (2025, 11 de julio). Autenticación de Firebase en Flutter con Riverpod (Edición 2025). Medium .
https://medium.com/@pravin_palukuru/firebase-authentication-in-flutter-with-riverpod-2025-edition-1ca04a3e0f

Prossinger, J. (2024, 5 de octubre). Autenticación de Flutter Firebase con Riverpod 2.5 y GoRouter. Medium .
https://medium.com/@jakob.prossinger/flutter-firebase-authentication-with-riverpod-2-5-and-gorouter-0311ad23550b

Tejaswini Dev. (10 de enero de 2025). Integrating Sign In with Apple in Flutter. Medium.
https://medium.com/@dtejaswini.06/integrating-sign-in-with-apple-in-flutter-privacy-first-authentication-for-
flutter-app-662df02a03e

WTF Code. (26 de agosto de 2025). Google Sign In Flutter Firebase.
https://codewtf.com/google-sign-in-flutter-firebase/
