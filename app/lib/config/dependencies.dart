import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/auth/auth_repository_local.dart';
import '../data/repositories/preferences/preferences_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository_local.dart';
import '../data/services/local_shopping_data_service.dart';
import '../domain/models/user_profile.dart';

/// Container de injeção de dependências por ambiente (padrão config/dependencies.dart do Flutter).
class AppDependencies {
  AppDependencies({
    required this.authRepository,
    required this.shoppingListRepository,
    required this.preferencesRepository,
  });

  factory AppDependencies.local({AuthUser? initialUser}) {
    const dataService = LocalShoppingDataService();
    return AppDependencies(
      authRepository: AuthRepositoryLocal(initialUser: initialUser),
      shoppingListRepository: ShoppingListRepositoryLocal(service: dataService),
      preferencesRepository: PreferencesRepositoryLocal(),
    );
  }

  final AuthRepository authRepository;
  final ShoppingListRepository shoppingListRepository;
  final PreferencesRepository preferencesRepository;
}
