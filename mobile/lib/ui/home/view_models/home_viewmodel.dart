import 'package:flutter/foundation.dart';
import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../data/repositories/shopping_list/shopping_list_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required ShoppingListRepository shoppingListRepository,
    required PreferencesRepository preferencesRepository,
  })  : _shoppingListRepository = shoppingListRepository,
        _preferencesRepository = preferencesRepository {
    addSuggestion = Command1<ShoppingItem, ProductSuggestion>(_addSuggestion);
    _shoppingListRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
  }

  final ShoppingListRepository _shoppingListRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<ShoppingItem, ProductSuggestion> addSuggestion;

  List<ShoppingList> get activeLists =>
      _shoppingListRepository.lists.where((l) => !l.isPlanned).toList();

  List<ShoppingList> get plannedLists =>
      _shoppingListRepository.lists.where((l) => l.isPlanned).toList();

  List<ProductSuggestion> get suggestions => _shoppingListRepository.suggestions;
  ShoppingList get activeList => _shoppingListRepository.activeList;
  bool get reducedMotion => _preferencesRepository.preferences.reducedMotion;

  void selectList(String id) => _shoppingListRepository.selectActiveList(id);

  Future<Result<ShoppingItem>> _addSuggestion(ProductSuggestion suggestion) {
    return _shoppingListRepository.addItem(
      listId: _shoppingListRepository.activeList.id,
      name: suggestion.name,
      unit: suggestion.unit,
      estimatedPrice: suggestion.estimatedPrice,
      icon: suggestion.icon,
    );
  }

  @override
  void dispose() {
    _shoppingListRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    addSuggestion.dispose();
    super.dispose();
  }
}
