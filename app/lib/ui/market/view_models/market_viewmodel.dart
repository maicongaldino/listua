import 'package:flutter/foundation.dart';
import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../data/repositories/shopping_list/shopping_list_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class MarketViewModel extends ChangeNotifier {
  MarketViewModel({
    required ShoppingListRepository shoppingListRepository,
    required PreferencesRepository preferencesRepository,
  })  : _shoppingListRepository = shoppingListRepository,
        _preferencesRepository = preferencesRepository {
    toggleItem = Command1<void, String>(_toggleItem);
    _shoppingListRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
  }

  final ShoppingListRepository _shoppingListRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<void, String> toggleItem;

  ShoppingList get activeList => _shoppingListRepository.activeList;
  bool get reducedMotion => _preferencesRepository.preferences.reducedMotion;

  List<ShoppingItem> get pendingItems =>
      activeList.items.where((i) => !i.isPurchased).toList();

  List<ShoppingItem> get purchasedItems =>
      activeList.items.where((i) => i.isPurchased).toList();

  List<ShoppingItem> get orderedItems => [...pendingItems, ...purchasedItems];

  bool get allDone => activeList.totalItems > 0 && pendingItems.isEmpty;

  Future<Result<void>> _toggleItem(String itemId) {
    return _shoppingListRepository.toggleItem(listId: activeList.id, itemId: itemId);
  }

  @override
  void dispose() {
    _shoppingListRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    toggleItem.dispose();
    super.dispose();
  }
}
