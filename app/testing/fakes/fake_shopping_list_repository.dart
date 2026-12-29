import 'package:listua_app/data/repositories/shopping_list/shopping_list_repository_local.dart';
import 'package:listua_app/data/services/local_shopping_data_service.dart';

/// Fake reutilizável de ShoppingListRepository (padrão testing/fakes/ de docs.flutter.dev).
class FakeShoppingListRepository extends ShoppingListRepositoryLocal {
  FakeShoppingListRepository() : super(service: const LocalShoppingDataService());
}
