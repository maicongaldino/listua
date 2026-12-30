import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../data/repositories/shopping_list/shopping_list_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class CreateListPayload {
  const CreateListPayload({
    required this.title,
    this.category = 'Mercado',
    this.budget,
    this.isPlanned = false,
  });

  final String title;
  final String category;
  final double? budget;
  final bool isPlanned;
}

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required AuthRepository authRepository,
    required ShoppingListRepository shoppingListRepository,
    required PreferencesRepository preferencesRepository,
  }) : _authRepository = authRepository,
       _shoppingListRepository = shoppingListRepository,
       _preferencesRepository = preferencesRepository {
    addSuggestion = Command1<ShoppingItem, ProductSuggestion>(_addSuggestion);
    createList = Command1<ShoppingList, CreateListPayload>(_createList);
    joinByShareCode = Command1<ShoppingList, String>(_joinByShareCode);
    _authRepository.addListener(notifyListeners);
    _shoppingListRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
  }

  final AuthRepository _authRepository;
  final ShoppingListRepository _shoppingListRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<ShoppingItem, ProductSuggestion> addSuggestion;
  late final Command1<ShoppingList, CreateListPayload> createList;
  late final Command1<ShoppingList, String> joinByShareCode;

  String get userDisplayName => _authRepository.currentUser?.displayName ?? 'Você';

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

  Future<Result<ShoppingList>> _createList(CreateListPayload payload) {
    return _shoppingListRepository.createList(
      title: payload.title,
      category: payload.category,
      budget: payload.budget,
      isPlanned: payload.isPlanned,
    );
  }

  Future<Result<ShoppingList>> _joinByShareCode(String code) {
    return _shoppingListRepository.joinByShareCode(code);
  }

  @override
  void dispose() {
    _authRepository.removeListener(notifyListeners);
    _shoppingListRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    addSuggestion.dispose();
    createList.dispose();
    joinByShareCode.dispose();
    super.dispose();
  }
}
