import '../data/repositories/preferences/preferences_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository.dart';
import '../data/repositories/shopping_list/shopping_list_repository_local.dart';
import '../data/services/local_shopping_data_service.dart';

/// Container de injeção de dependências por ambiente (padrão config/dependencies.dart do Flutter).
class AppDependencies {
  AppDependencies({
    required this.shoppingListRepository,
    required this.preferencesRepository,
  });

  factory AppDependencies.local() {
    const dataService = LocalShoppingDataService();
    return AppDependencies(
      shoppingListRepository: ShoppingListRepositoryLocal(service: dataService),
      preferencesRepository: PreferencesRepositoryLocal(),
    );
  }

  final ShoppingListRepository shoppingListRepository;
  final PreferencesRepository preferencesRepository;
}
