import 'package:flutter/foundation.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/auth/auth_repository_local.dart';
import '../data/repositories/auth/auth_repository_remote.dart';
import '../data/repositories/preferences/preferences_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository_local.dart';
import '../data/repositories/shopping_list/shopping_list_repository_remote.dart';
import '../data/services/listua_api_client.dart';
import '../data/services/local_shopping_data_service.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/supabase_realtime_service.dart';
import '../data/services/supabase_storage_service.dart';
import '../domain/models/user_profile.dart';
import '../utils/web_browser_launcher.dart';
import 'environment.dart';

/// Container de injeção de dependências por ambiente (padrão `config/dependencies.dart` do Flutter).
class AppDependencies {
  AppDependencies({
    required this.authRepository,
    required this.shoppingListRepository,
    required this.preferencesRepository,
    this.initialUri,
  });

  /// Decide automaticamente entre modo remoto (quando `--dart-define=LISTUA_API_URL` está definido)
  /// e modo local/offline para desenvolvimento e testes rápidos.
  factory AppDependencies.fromEnvironment({
    AppEnvironment? environment,
    AuthUser? initialUser,
    Uri? initialUri,
  }) {
    final env = environment ?? AppEnvironment.fromDartDefine();
    if (!env.isRemoteEnabled) {
      return AppDependencies.local(
        initialUser: initialUser,
        storage: SharedPreferencesStorageService(),
      );
    }
    return AppDependencies.remote(
      environment: env,
      initialUser: initialUser,
      storage: SharedPreferencesStorageService(),
      initialUri: initialUri,
    );
  }

  factory AppDependencies.local({AuthUser? initialUser, LocalStorageService? storage}) {
    const dataService = LocalShoppingDataService();
    return AppDependencies(
      authRepository: AuthRepositoryLocal(initialUser: initialUser),
      shoppingListRepository: ShoppingListRepositoryLocal(service: dataService),
      preferencesRepository: PreferencesRepositoryLocal(storage: storage),
    );
  }

  factory AppDependencies.remote({
    required AppEnvironment environment,
    AuthUser? initialUser,
    LocalStorageService? storage,
    Uri? initialUri,
  }) {
    AuthRepositoryRemote? remoteAuth;
    final apiClient = ListuaApiClient(
      baseUrl: environment.apiBaseUrl,
      tokenProvider: () => remoteAuth?.accessToken,
      devUserIdProvider: () => remoteAuth?.currentUser?.id,
    );

    final AuthRepository authRepository;
    SupabaseRealtimeService? realtimeService;
    SupabaseStorageService? storageService;
    if (environment.isSupabaseConfigured) {
      remoteAuth = AuthRepositoryRemote(
        supabaseUrl: environment.supabaseUrl,
        supabaseAnonKey: environment.supabaseAnonKey,
        apiClient: apiClient,
        storage: storage,
        onLaunchOAuthUrl: kIsWeb ? launchExternalUrl : null,
        oauthRedirectUrl: kIsWeb ? Uri.base.origin : null,
        initialUser: initialUser,
      );
      authRepository = remoteAuth;
      realtimeService = SupabaseRealtimeService(
        supabaseUrl: environment.supabaseUrl,
        supabaseAnonKey: environment.supabaseAnonKey,
      );
      storageService = SupabaseStorageService(
        supabaseUrl: environment.supabaseUrl,
        supabaseAnonKey: environment.supabaseAnonKey,
        tokenProvider: () => remoteAuth?.accessToken,
        userIdProvider: () => remoteAuth?.currentUser?.id,
      );
    } else {
      authRepository = AuthRepositoryLocal(initialUser: initialUser);
    }

    final shoppingListRepository = ShoppingListRepositoryRemote(
      apiClient: apiClient,
      realtimeService: realtimeService,
      storageService: storageService,
      localStorage: storage,
      actorNameProvider: () => authRepository.currentUser?.displayName,
      currentAuthUserIdProvider: () => authRepository.currentUser?.id,
    );

    return AppDependencies(
      authRepository: authRepository,
      shoppingListRepository: shoppingListRepository,
      preferencesRepository: PreferencesRepositoryLocal(storage: storage),
      initialUri: initialUri,
    );
  }

  final AuthRepository authRepository;
  final ShoppingListRepository shoppingListRepository;
  final PreferencesRepository preferencesRepository;
  final Uri? initialUri;

  /// Restaura preferências (tema/movimento) e sessão autenticada ao iniciar o app/PWA.
  Future<void> initialize() async {
    final callbackUri = initialUri ?? Uri.base;
    await preferencesRepository.hydrate();

    final auth = authRepository;
    if (auth is AuthRepositoryRemote) {
      final hasAuthCallback =
          kIsWeb &&
          (callbackUri.fragment.contains('access_token=') ||
              callbackUri.fragment.contains('error=') ||
              callbackUri.queryParameters.containsKey('error'));
      if (hasAuthCallback) {
        await auth.completeOAuthCallback(callbackUri);
        clearUrlAuthFragment();
      } else {
        await auth.restoreSession();
      }

      final lists = shoppingListRepository;
      if (lists is ShoppingListRepositoryRemote) {
        Future<void> syncListsForAuthenticatedUser() async {
          if (!auth.isAuthenticated) return;
          lists.startRealtime(accessToken: auth.accessToken);
          await lists.refresh();
        }

        if (auth.isAuthenticated) {
          await syncListsForAuthenticatedUser();
        }

        var wasAuthenticated = auth.isAuthenticated;
        auth.addListener(() {
          final isNowAuthenticated = auth.isAuthenticated;
          if (!wasAuthenticated && isNowAuthenticated) {
            syncListsForAuthenticatedUser();
          }
          wasAuthenticated = isNowAuthenticated;
        });
      }
    }
  }
}
