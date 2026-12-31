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
  Future<Result<void>> toggleItem({required String listId, required String itemId}) async {
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));

    final list = _lists[idx];
    String? toggledName;
    var nowPurchased = false;

    final updatedItems = list.items.map((item) {
      if (item.id != itemId) return item;
      toggledName = item.name;
      nowPurchased = !item.isPurchased;
      return item.copyWith(isPurchased: nowPurchased, purchasedBy: nowPurchased ? 'Você' : null);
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
    String? photoUrl,
    String? barcode,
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
      photoUrl: photoUrl,
      barcode: barcode,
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
  Future<Result<ShoppingList>> createList({
    required String title,
    String category = 'Mercado',
    double? budget,
    bool isPlanned = false,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Result.error(Exception('Informe o nome da lista.'));

    final ts = DateTime.now().microsecondsSinceEpoch;
    final id = 'list-$ts';
    final created = ShoppingList(
      id: id,
      title: trimmed,
      category: category,
      icon: _iconForCategory(category),
      shareCode: 'LST-${id.substring(id.length - 6).toUpperCase()}',
      budget: budget,
      isPlanned: isPlanned,
      recentActivity: 'Criada agora',
      collaborators: const [Collaborator(name: 'Você', initials: 'VC', isShoppingNow: true)],
      items: const [],
    );
    _lists.insert(0, created);
    _activeListId = id;
    notifyListeners();
    return Result.ok(created);
  }

  @override
  Future<Result<ShoppingList>> joinByShareCode(String shareCode) async {
    final code = shareCode.trim().toUpperCase();
    if (code.length < 4) {
      return Result.error(Exception('Informe um código de convite válido (ex.: LST-8A4F2C).'));
    }

    final existing = _lists.where((l) => l.shareCode.toUpperCase() == code);
    if (existing.isNotEmpty) {
      _activeListId = existing.first.id;
      notifyListeners();
      return Result.ok(existing.first);
    }

    final joined = ShoppingList(
      id: 'invite-${DateTime.now().microsecondsSinceEpoch}',
      title: 'Lista Compartilhada ($code)',
      category: 'Mercado',
      icon: Icons.group_rounded,
      shareCode: code,
      recentActivity: 'Você entrou via código $code',
      collaborators: const [
        Collaborator(name: 'Ana', initials: 'AN', isShoppingNow: true),
        Collaborator(name: 'Você', initials: 'VC', isShoppingNow: true),
      ],
      items: const [
        ShoppingItem(id: 'inv-1', name: 'Arroz integral', quantity: 1, unit: 'kg'),
        ShoppingItem(id: 'inv-2', name: 'Azeite extravirgem', quantity: 1, unit: 'un'),
      ],
    );
    _lists.insert(0, joined);
    _activeListId = joined.id;
    notifyListeners();
    return Result.ok(joined);
  }

  @override
  Future<Result<void>> deleteList(String listId) async {
    if (_lists.length <= 1) {
      return Result.error(Exception('Mantenha pelo menos uma lista ativa.'));
    }
    _lists.removeWhere((l) => l.id == listId);
    if (!_lists.any((l) => l.id == _activeListId)) {
      _activeListId = _lists.first.id;
    }
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<ShoppingItem>> updateItem({
    required String listId,
    required String itemId,
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    String? photoUrl,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return Result.error(Exception('Informe o nome do produto.'));

    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));

    final list = _lists[idx];
    ShoppingItem? updatedItem;
    final items = list.items.map((item) {
      if (item.id != itemId) return item;
      updatedItem = item.copyWith(
        name: trimmed,
        quantity: quantity,
        unit: unit,
        notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
        estimatedPrice: estimatedPrice,
        photoUrl: photoUrl,
      );
      return updatedItem!;
    }).toList();

    if (updatedItem == null) return Result.error(Exception('Produto não encontrado'));

    _lists[idx] = list.copyWith(items: items, recentActivity: 'Você editou $trimmed');
    notifyListeners();
    return Result.ok(updatedItem!);
  }

  @override
  Future<Result<HistoryEntry>> completeList(String listId) async {
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return Result.error(Exception('Lista não encontrada'));

    final list = _lists[idx];
    final now = DateTime.now();
    const months = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    final dateLabel = '${now.day} ${months[now.month - 1]} ${now.year}';
    final entry = HistoryEntry(
      id: 'hist-${now.microsecondsSinceEpoch}',
      title: list.title,
      dateLabel: dateLabel,
      totalSpent: list.purchasedTotal,
      itemsCount: list.purchasedItems,
      items: list.items,
    );
    _history.insert(0, entry);
    _lists[idx] = list.copyWith(
      items: list.items.map((i) => i.copyWith(isPurchased: false)).toList(),
      isPlanned: true,
      recentActivity: 'Finalizada em $dateLabel',
    );
    notifyListeners();
    return Result.ok(entry);
  }

  @override
  Future<Result<void>> removeItem({required String listId, required String itemId}) async {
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
      collaborators: const [Collaborator(name: 'Maicon', initials: 'MG', isShoppingNow: false)],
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

  static IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('evento') || lower.contains('churrasco')) {
      return Icons.local_fire_department_outlined;
    }
    if (lower.contains('farm') || lower.contains('cuidado')) {
      return Icons.medical_services_outlined;
    }
    return Icons.shopping_basket_rounded;
  }
}
