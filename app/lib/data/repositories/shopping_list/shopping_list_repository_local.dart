import 'package:flutter/material.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/result.dart';
import '../../services/local_shopping_data_service.dart';
import 'shopping_list_repository.dart';

/// Implementação local do ShoppingListRepository (Single Source of Truth para dev/offline).
class ShoppingListRepositoryLocal extends ShoppingListRepository {
  ShoppingListRepositoryLocal({required LocalShoppingDataService service})
      : _lists = List.of(service.getInitialLists()),
        _suggestions = List.of(service.getSuggestions()),
        _history = List.of(service.getHistory());

  final List<ShoppingList> _lists;
  final List<ProductSuggestion> _suggestions;
  final List<HistoryEntry> _history;
  String _activeListId = 'list-semana';

  @override
  List<ShoppingList> get lists => List.unmodifiable(_lists);

  @override
  List<ProductSuggestion> get suggestions => List.unmodifiable(_suggestions);

  @override
  List<HistoryEntry> get history => List.unmodifiable(_history);

  @override
  String get activeListId => _activeListId;

  @override
  ShoppingList get activeList =>
      _lists.firstWhere((l) => l.id == _activeListId, orElse: () => _lists.first);

  @override
  void selectActiveList(String id) {
    _activeListId = id;
    notifyListeners();
  }

  @override
  Future<Result<ShoppingList>> getListById(String id) async {
    final idx = _lists.indexWhere((l) => l.id == id);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));
    return Result.ok(_lists[idx]);
  }

  @override
  Future<Result<void>> toggleItem({
    required String listId,
    required String itemId,
  }) async {
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));

    final list = _lists[idx];
    String? toggledName;
    var nowPurchased = false;

    final updatedItems = list.items.map((item) {
      if (item.id != itemId) return item;
      toggledName = item.name;
      nowPurchased = !item.isPurchased;
      return item.copyWith(
        isPurchased: nowPurchased,
        purchasedBy: nowPurchased ? 'Você' : null,
      );
    }).toList();

    _lists[idx] = list.copyWith(
      items: updatedItems,
      isPlanned: false,
      recentActivity: toggledName == null
          ? list.recentActivity
          : nowPurchased
              ? 'Você marcou $toggledName agora'
              : 'Você desmarcou $toggledName agora',
    );
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<ShoppingItem>> addItem({
    required String listId,
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    IconData icon = Icons.shopping_bag_outlined,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Result.error(Exception('Nome do produto é obrigatório'));
    }

    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));

    final list = _lists[idx];
    final newItem = ShoppingItem(
      id: 'item-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      quantity: quantity <= 0 ? 1 : quantity,
      unit: unit.trim().isEmpty ? 'un' : unit.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      estimatedPrice: estimatedPrice,
      icon: icon,
    );

    _lists[idx] = list.copyWith(
      items: [newItem, ...list.items],
      recentActivity: 'Você adicionou $trimmed agora',
    );
    notifyListeners();
    return Result.ok(newItem);
  }

  @override
  Future<Result<void>> removeItem({
    required String listId,
    required String itemId,
  }) async {
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));

    final list = _lists[idx];
    _lists[idx] = list.copyWith(
      items: list.items.where((i) => i.id != itemId).toList(),
      recentActivity: 'Item removido agora',
    );
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<ShoppingList>> duplicateFromHistory(HistoryEntry entry) async {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final newId = 'list-$ts';
    final duplicated = ShoppingList(
      id: newId,
      title: '${entry.title} (Nova)',
      category: 'Mercado',
      icon: Icons.shopping_basket_rounded,
      shareCode: 'LST-${newId.substring(newId.length - 6).toUpperCase()}',
      budget: entry.totalSpent,
      recentActivity: 'Duplicada do histórico agora',
      collaborators: const [
        Collaborator(name: 'Maicon', initials: 'MG', isShoppingNow: false),
      ],
      items: entry.items
          .map(
            (i) => ShoppingItem(
              id: 'dup-${i.id}-$ts',
              name: i.name,
              quantity: i.quantity,
              unit: i.unit,
              estimatedPrice: i.estimatedPrice,
            ),
          )
          .toList(),
    );
    _lists.insert(0, duplicated);
    _activeListId = newId;
    notifyListeners();
    return Result.ok(duplicated);
  }
}
