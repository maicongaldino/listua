import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../data/repositories/shopping_list/shopping_list_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../list_detail/view_models/list_detail_viewmodel.dart';

class MarketViewModel extends ChangeNotifier {
  MarketViewModel({
    required ShoppingListRepository shoppingListRepository,
    required PreferencesRepository preferencesRepository,
  }) : _shoppingListRepository = shoppingListRepository,
       _preferencesRepository = preferencesRepository {
    toggleItem = Command1<void, String>(_toggleItem);
    completeList = Command0<HistoryEntry>(_completeList);
    _shoppingListRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
    _noticeSub = _shoppingListRepository.itemNotices.listen((notice) {
      if (notice.listId != activeList.id) return;
      _activeNotice = notice;
      _noticeTimer?.cancel();
      _noticeTimer = Timer(const Duration(milliseconds: 4500), dismissNotice);
      notifyListeners();
    });
  }

  final ShoppingListRepository _shoppingListRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<void, String> toggleItem;
  late final Command0<HistoryEntry> completeList;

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

  ShoppingList get activeList => _shoppingListRepository.activeList;
  List<ShoppingList> get allLists => _shoppingListRepository.lists;
  bool get reducedMotion => _preferencesRepository.preferences.reducedMotion;
  int get pendingOfflineCount => _shoppingListRepository.pendingOfflineCount;

  void selectList(String listId) => _shoppingListRepository.selectActiveList(listId);

  Future<Result<ShoppingItem>> addItem(AddItemPayload payload) {
    return _shoppingListRepository.addItem(
      listId: activeList.id,
      name: payload.name,
      quantity: payload.quantity,
      unit: payload.unit,
      notes: payload.notes,
      estimatedPrice: payload.estimatedPrice,
      photoUrl: payload.photoUrl,
      barcode: payload.barcode,
    );
  }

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

  List<ShoppingItem> get pendingItems => activeList.items.where((i) => !i.isPurchased).toList();

  List<ShoppingItem> get purchasedItems => activeList.items.where((i) => i.isPurchased).toList();

  List<ShoppingItem> get orderedItems => [...pendingItems, ...purchasedItems];

  bool get allDone => activeList.totalItems > 0 && pendingItems.isEmpty;

  Future<Result<void>> _toggleItem(String itemId) {
    return _shoppingListRepository.toggleItem(listId: activeList.id, itemId: itemId);
  }

  /// Permite marcar vários itens em sequência sem travar outros itens enquanto a API responde.
  Future<Result<void>> toggleItemNow(String itemId) => _toggleItem(itemId);

  Future<Result<HistoryEntry>> _completeList() {
    return _shoppingListRepository.completeList(activeList.id);
  }

  Future<void> refresh() async {
    await _shoppingListRepository.refreshData();
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _noticeSub?.cancel();
    _shoppingListRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    toggleItem.dispose();
    completeList.dispose();
    super.dispose();
  }
}
