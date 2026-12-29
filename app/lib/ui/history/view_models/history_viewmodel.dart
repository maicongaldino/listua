import 'package:flutter/foundation.dart';
import '../../../data/repositories/shopping_list/shopping_list_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({required ShoppingListRepository shoppingListRepository})
      : _shoppingListRepository = shoppingListRepository {
    duplicateList = Command1<ShoppingList, HistoryEntry>(_duplicateList);
    _shoppingListRepository.addListener(notifyListeners);
  }

  final ShoppingListRepository _shoppingListRepository;
  late final Command1<ShoppingList, HistoryEntry> duplicateList;

  List<HistoryEntry> get history => _shoppingListRepository.history;

  Future<Result<ShoppingList>> _duplicateList(HistoryEntry entry) {
    return _shoppingListRepository.duplicateFromHistory(entry);
  }

  @override
  void dispose() {
    _shoppingListRepository.removeListener(notifyListeners);
    duplicateList.dispose();
    super.dispose();
  }
}
