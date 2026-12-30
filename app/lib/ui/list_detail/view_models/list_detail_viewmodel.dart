import 'package:flutter/foundation.dart';

import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../data/repositories/shopping_list/shopping_list_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class AddItemPayload {
  const AddItemPayload({
    required this.name,
    this.quantity = 1,
    this.unit = 'un',
    this.notes,
    this.estimatedPrice,
  });

  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final double? estimatedPrice;
}

class UpdateItemPayload {
  const UpdateItemPayload({
    required this.itemId,
    required this.name,
    this.quantity = 1,
    this.unit = 'un',
    this.notes,
    this.estimatedPrice,
  });

  final String itemId;
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final double? estimatedPrice;
}

class ListDetailViewModel extends ChangeNotifier {
  ListDetailViewModel({
    required this.listId,
    required ShoppingListRepository shoppingListRepository,
    required PreferencesRepository preferencesRepository,
  }) : _shoppingListRepository = shoppingListRepository,
       _preferencesRepository = preferencesRepository {
    addItem = Command1<ShoppingItem, AddItemPayload>(_addItem);
    updateItem = Command1<ShoppingItem, UpdateItemPayload>(_updateItem);
    toggleItem = Command1<void, String>(_toggleItem);
    removeItem = Command1<void, String>(_removeItem);
    _shoppingListRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
  }

  final String listId;
  final ShoppingListRepository _shoppingListRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<ShoppingItem, AddItemPayload> addItem;
  late final Command1<ShoppingItem, UpdateItemPayload> updateItem;
  late final Command1<void, String> toggleItem;
  late final Command1<void, String> removeItem;

  ShoppingList get list => _shoppingListRepository.lists.firstWhere(
    (l) => l.id == listId,
    orElse: () => _shoppingListRepository.activeList,
  );

  bool get reducedMotion => _preferencesRepository.preferences.reducedMotion;

  Future<Result<ShoppingItem>> _addItem(AddItemPayload payload) {
    return _shoppingListRepository.addItem(
      listId: listId,
      name: payload.name,
      quantity: payload.quantity,
      unit: payload.unit,
      notes: payload.notes,
      estimatedPrice: payload.estimatedPrice,
    );
  }

  Future<Result<ShoppingItem>> _updateItem(UpdateItemPayload payload) {
    return _shoppingListRepository.updateItem(
      listId: listId,
      itemId: payload.itemId,
      name: payload.name,
      quantity: payload.quantity,
      unit: payload.unit,
      notes: payload.notes,
      estimatedPrice: payload.estimatedPrice,
    );
  }

  Future<Result<void>> _toggleItem(String itemId) {
    return _shoppingListRepository.toggleItem(listId: listId, itemId: itemId);
  }

  Future<Result<void>> _removeItem(String itemId) {
    return _shoppingListRepository.removeItem(listId: listId, itemId: itemId);
  }

  @override
  void dispose() {
    _shoppingListRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    addItem.dispose();
    updateItem.dispose();
    toggleItem.dispose();
    removeItem.dispose();
    super.dispose();
  }
}
