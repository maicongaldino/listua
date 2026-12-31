import 'dart:async';
import 'dart:typed_data';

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
    this.photoUrl,
    this.barcode,
  });

  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final double? estimatedPrice;
  final String? photoUrl;
  final String? barcode;
}

class UpdateItemPayload {
  const UpdateItemPayload({
    required this.itemId,
    required this.name,
    this.quantity = 1,
    this.unit = 'un',
    this.notes,
    this.estimatedPrice,
    this.photoUrl,
  });

  final String itemId;
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final double? estimatedPrice;
  final String? photoUrl;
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
    deleteList = Command0<void>(_deleteList);
    addItem.addListener(notifyListeners);
    deleteList.addListener(notifyListeners);
    _shoppingListRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
    _noticeSub = _shoppingListRepository.itemNotices.listen((notice) {
      if (notice.listId != listId) return;
      _activeNotice = notice;
      _noticeTimer?.cancel();
      _noticeTimer = Timer(const Duration(milliseconds: 4500), dismissNotice);
      notifyListeners();
    });
  }

  final String listId;
  final ShoppingListRepository _shoppingListRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<ShoppingItem, AddItemPayload> addItem;
  late final Command1<ShoppingItem, UpdateItemPayload> updateItem;
  late final Command1<void, String> toggleItem;
  late final Command1<void, String> removeItem;
  late final Command0<void> deleteList;

  final Set<String> _updatingItemIds = <String>{};
  final Set<String> _removingItemIds = <String>{};
  StreamSubscription<InListItemNotice>? _noticeSub;
  Timer? _noticeTimer;
  InListItemNotice? _activeNotice;

  InListItemNotice? get activeNotice => _activeNotice;

  void dismissNotice() {
    if (_activeNotice == null) return;
    _activeNotice = null;
    _noticeTimer?.cancel();
    notifyListeners();
  }

  ShoppingList get list => _shoppingListRepository.lists.firstWhere(
    (l) => l.id == listId,
    orElse: () => _shoppingListRepository.activeList,
  );

  bool get reducedMotion => _preferencesRepository.preferences.reducedMotion;
  bool get isAddingItem => addItem.running;
  bool get isDeletingList => deleteList.running;
  bool isUpdatingItem(String itemId) => _updatingItemIds.contains(itemId);
  bool isRemovingItem(String itemId) => _removingItemIds.contains(itemId);

  Future<Result<String>> uploadItemPhoto({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) {
    return _shoppingListRepository.uploadItemPhoto(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  Future<Result<ShoppingItem>> _addItem(AddItemPayload payload) {
    return _shoppingListRepository.addItem(
      listId: listId,
      name: payload.name,
      quantity: payload.quantity,
      unit: payload.unit,
      notes: payload.notes,
      estimatedPrice: payload.estimatedPrice,
      photoUrl: payload.photoUrl,
      barcode: payload.barcode,
    );
  }

  Future<Result<ShoppingItem>> _updateItem(UpdateItemPayload payload) async {
    _updatingItemIds.add(payload.itemId);
    notifyListeners();
    try {
      return await _shoppingListRepository.updateItem(
        listId: listId,
        itemId: payload.itemId,
        name: payload.name,
        quantity: payload.quantity,
        unit: payload.unit,
        notes: payload.notes,
        estimatedPrice: payload.estimatedPrice,
        photoUrl: payload.photoUrl,
      );
    } finally {
      _updatingItemIds.remove(payload.itemId);
      notifyListeners();
    }
  }

  Future<Result<void>> _toggleItem(String itemId) {
    return _shoppingListRepository.toggleItem(listId: listId, itemId: itemId);
  }

  /// Permite marcar vários itens em sequência sem fila global, com proteção por item no repositório.
  Future<Result<void>> toggleItemNow(String itemId) => _toggleItem(itemId);

  Future<Result<void>> _removeItem(String itemId) async {
    _removingItemIds.add(itemId);
    notifyListeners();
    try {
      return await _shoppingListRepository.removeItem(listId: listId, itemId: itemId);
    } finally {
      _removingItemIds.remove(itemId);
      notifyListeners();
    }
  }

  Future<Result<void>> _deleteList() {
    return _shoppingListRepository.deleteList(listId);
  }

  Future<void> refresh() async {
    await _shoppingListRepository.refreshData();
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _noticeSub?.cancel();
    addItem.removeListener(notifyListeners);
    deleteList.removeListener(notifyListeners);
    _shoppingListRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    addItem.dispose();
    updateItem.dispose();
    toggleItem.dispose();
    removeItem.dispose();
    deleteList.dispose();
    super.dispose();
  }
}
