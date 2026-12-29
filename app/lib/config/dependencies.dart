import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/auth/auth_repository_local.dart';
import '../data/repositories/auth/auth_repository_remote.dart';
import '../data/repositories/preferences/preferences_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository_local.dart';
import '../data/repositories/shopping_list/shopping_list_repository_remote.dart';
import '../data/services/listua_api_client.dart';
import '../data/services/local_shopping_data_service.dart';
import '../data/services/supabase_realtime_service.dart';
import '../domain/models/user_profile.dart';
import 'environment.dart';

/// Container de injeção de dependências por ambiente (padrão `config/dependencies.dart` do Flutter).
class AppDependencies {
  AppDependencies({
    required this.authRepository,
    required this.shoppingListRepository,
    required this.preferencesRepository,
  });

  /// Decide automaticamente entre modo remoto (quando `--dart-define=LISTUA_API_URL` está definido)
  /// e modo local/offline para desenvolvimento e testes rápidos.
  factory AppDependencies.fromEnvironment({
    AppEnvironment? environment,
    AuthUser? initialUser,
  }) {
    final env = environment ?? AppEnvironment.fromDartDefine();
    if (!env.isRemoteEnabled) {
      return AppDependencies.local(initialUser: initialUser);
    }
    return AppDependencies.remote(
      environment: env,
      initialUser: initialUser,
    );
  }

  factory AppDependencies.local({AuthUser? initialUser}) {
    const dataService = LocalShoppingDataService();
    return AppDependencies(
      authRepository: AuthRepositoryLocal(initialUser: initialUser),
      shoppingListRepository: ShoppingListRepositoryLocal(service: dataService),
      preferencesRepository: PreferencesRepositoryLocal(),
    );
  }

  factory AppDependencies.remote({
    required AppEnvironment environment,
    AuthUser? initialUser,
  }) {
    AuthRepositoryRemote? remoteAuth;
    final apiClient = ListuaApiClient(
      baseUrl: environment.apiBaseUrl,
      tokenProvider: () => remoteAuth?.accessToken,
      devUserIdProvider: () => remoteAuth?.currentUser?.id,
    );

    final AuthRepository authRepository;
    SupabaseRealtimeService? realtimeService;
    if (environment.isSupabaseConfigured) {
      remoteAuth = AuthRepositoryRemote(
        supabaseUrl: environment.supabaseUrl,
        supabaseAnonKey: environment.supabaseAnonKey,
        apiClient: apiClient,
        initialUser: initialUser,
      );
      authRepository = remoteAuth;
      realtimeService = SupabaseRealtimeService(
        supabaseUrl: environment.supabaseUrl,
        supabaseAnonKey: environment.supabaseAnonKey,
      );
    } else {
      authRepository = AuthRepositoryLocal(initialUser: initialUser);
    }

    final shoppingListRepository = ShoppingListRepositoryRemote(
      apiClient: apiClient,
      realtimeService: realtimeService,
      actorNameProvider: () => authRepository.currentUser?.displayName,
    );

    return AppDependencies(
      authRepository: authRepository,
      shoppingListRepository: shoppingListRepository,
      preferencesRepository: PreferencesRepositoryLocal(),
    );
  }

  final AuthRepository authRepository;
  final ShoppingListRepository shoppingListRepository;
  final PreferencesRepository preferencesRepository;
}
