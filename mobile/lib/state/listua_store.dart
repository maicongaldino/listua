import 'package:flutter/material.dart';
import '../models/shopping_models.dart';

class ListuaStore extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _reducedMotion = false;
  bool _notificationsEnabled = true;
  String _activeListId = 'list-semana';

  final List<ShoppingListModel> _lists = [
    const ShoppingListModel(
      id: 'list-semana',
      title: 'Compras da Semana',
      category: 'Mercado',
      icon: Icons.shopping_basket_rounded,
      shareCode: 'LST-8A4F2C',
      budget: 450.0,
      recentActivity: 'Ana marcou Leite integral há 2 min',
      collaborators: [
        CollaboratorModel(name: 'Maicon', initials: 'MG', isShoppingNow: true),
        CollaboratorModel(name: 'Ana', initials: 'AN', isShoppingNow: true),
        CollaboratorModel(name: 'Lucas', initials: 'LC', isShoppingNow: false),
      ],
      items: [
        ShoppingItemModel(
          id: 'i1',
          name: 'Café em grãos especial',
          quantity: 1,
          unit: 'pct',
          notes: 'Torra média 500g',
          estimatedPrice: 38.90,
          icon: Icons.coffee_rounded,
          isPurchased: true,
          purchasedBy: 'Maicon',
        ),
        ShoppingItemModel(
          id: 'i2',
          name: 'Leite integral',
          quantity: 3,
          unit: 'un',
          estimatedPrice: 5.90,
          icon: Icons.local_drink_rounded,
          isPurchased: true,
          purchasedBy: 'Ana',
        ),
        ShoppingItemModel(
          id: 'i3',
          name: 'Abacate Hass',
          quantity: 2,
          unit: 'un',
          notes: 'Escolher mais firmes',
          estimatedPrice: 7.00,
          icon: Icons.eco_rounded,
        ),
        ShoppingItemModel(
          id: 'i4',
          name: 'Azeite extravirgem',
          quantity: 1,
          unit: 'un',
          notes: '500ml vidro escuro',
          estimatedPrice: 42.50,
          icon: Icons.water_drop_rounded,
        ),
        ShoppingItemModel(
          id: 'i5',
          name: 'Pão de fermentação natural',
          quantity: 1,
          unit: 'un',
          estimatedPrice: 18.00,
          icon: Icons.bakery_dining_rounded,
        ),
      ],
    ),
    const ShoppingListModel(
      id: 'list-churrasco',
      title: 'Churrasco de Domingo',
      category: 'Evento',
      icon: Icons.outdoor_grill_rounded,
      shareCode: 'LST-9B2E11',
      budget: 320.0,
      isPlanned: true,
      recentActivity: 'Planejada para domingo',
      collaborators: [
        CollaboratorModel(name: 'Maicon', initials: 'MG', isShoppingNow: false),
        CollaboratorModel(name: 'Ana', initials: 'AN', isShoppingNow: false),
      ],
      items: [
        ShoppingItemModel(
          id: 'c1',
          name: 'Picanha fatiada',
          quantity: 1.5,
          unit: 'kg',
          estimatedPrice: 79.90,
          icon: Icons.restaurant_rounded,
        ),
        ShoppingItemModel(
          id: 'c2',
          name: 'Carvão vegetal',
          quantity: 1,
          unit: 'sc',
          estimatedPrice: 28.00,
          icon: Icons.local_fire_department_rounded,
        ),
      ],
    ),
    const ShoppingListModel(
      id: 'list-farmacia',
      title: 'Farmácia & Casa',
      category: 'Cuidados',
      icon: Icons.medical_services_rounded,
      shareCode: 'LST-3C7D90',
      isPlanned: true,
      recentActivity: 'Atualizada ontem',
      collaborators: [
        CollaboratorModel(name: 'Maicon', initials: 'MG', isShoppingNow: false),
      ],
      items: [
        ShoppingItemModel(
          id: 'f1',
          name: 'Protetor solar FPS 50',
          quantity: 1,
          unit: 'un',
          estimatedPrice: 64.90,
          icon: Icons.wb_sunny_rounded,
        ),
      ],
    ),
  ];

  final List<ProductSuggestionModel> suggestions = const [
    ProductSuggestionModel(name: 'Ovos caipira', unit: 'dz', estimatedPrice: 16.50, icon: Icons.egg_rounded),
    ProductSuggestionModel(name: 'Banana prata', unit: 'kg', estimatedPrice: 8.90, icon: Icons.eco_rounded),
    ProductSuggestionModel(name: 'Queijo minas', unit: 'un', estimatedPrice: 22.00, icon: Icons.lunch_dining_rounded),
    ProductSuggestionModel(name: 'Detergente neutro', unit: 'un', estimatedPrice: 3.50, icon: Icons.cleaning_services_rounded),
  ];

  final List<HistoryEntryModel> _history = [
    const HistoryEntryModel(
      id: 'h1',
      title: 'Mercado do Mês',
      dateLabel: '18 dez 2026',
      totalSpent: 418.40,
      itemsCount: 18,
      items: [
        ShoppingItemModel(id: 'hi1', name: 'Arroz integral', quantity: 2, unit: 'kg', estimatedPrice: 12.90),
        ShoppingItemModel(id: 'hi2', name: 'Feijão carioca', quantity: 2, unit: 'kg', estimatedPrice: 9.50),
        ShoppingItemModel(id: 'hi3', name: 'Café em grãos', quantity: 1, unit: 'pct', estimatedPrice: 38.90),
      ],
    ),
    const HistoryEntryModel(
      id: 'h2',
      title: 'Feira Orgânica',
      dateLabel: '11 dez 2026',
      totalSpent: 126.00,
      itemsCount: 9,
      items: [
        ShoppingItemModel(id: 'hi4', name: 'Tomate cereja', quantity: 2, unit: 'cx', estimatedPrice: 8.50),
        ShoppingItemModel(id: 'hi5', name: 'Alface americana', quantity: 2, unit: 'un', estimatedPrice: 5.00),
      ],
    ),
  ];

  ThemeMode get themeMode => _themeMode;
  bool get reducedMotion => _reducedMotion;
  bool get notificationsEnabled => _notificationsEnabled;
  List<ShoppingListModel> get activeLists => _lists.where((l) => !l.isPlanned).toList();
  List<ShoppingListModel> get plannedLists => _lists.where((l) => l.isPlanned).toList();
  List<ShoppingListModel> get allLists => List.unmodifiable(_lists);
  List<HistoryEntryModel> get history => List.unmodifiable(_history);

  ShoppingListModel get activeList =>
      _lists.firstWhere((l) => l.id == _activeListId, orElse: () => _lists.first);

  void selectActiveList(String id) {
    _activeListId = id;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setReducedMotion(bool value) {
    _reducedMotion = value;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void toggleItem(String listId, String itemId) {
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return;
    final list = _lists[idx];
    String? toggledName;
    bool nowPurchased = false;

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
  }

  void addItem(
    String listId, {
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    IconData icon = Icons.shopping_bag_outlined,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return;

    final list = _lists[idx];
    final newItem = ShoppingItemModel(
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
  }

  void removeItem(String listId, String itemId) {
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return;
    final list = _lists[idx];
    _lists[idx] = list.copyWith(
      items: list.items.where((i) => i.id != itemId).toList(),
      recentActivity: 'Item removido agora',
    );
    notifyListeners();
  }

  ShoppingListModel duplicateFromHistory(HistoryEntryModel entry) {
    final newId = 'list-${DateTime.now().microsecondsSinceEpoch}';
    final duplicated = ShoppingListModel(
      id: newId,
      title: '${entry.title} (Nova)',
      category: 'Mercado',
      icon: Icons.shopping_basket_rounded,
      shareCode: 'LST-${newId.substring(newId.length - 6).toUpperCase()}',
      budget: entry.totalSpent,
      recentActivity: 'Duplicada do histórico agora',
      collaborators: const [
        CollaboratorModel(name: 'Maicon', initials: 'MG', isShoppingNow: false),
      ],
      items: entry.items
          .map((i) => ShoppingItemModel(
                id: 'dup-${i.id}-${DateTime.now().microsecondsSinceEpoch}',
                name: i.name,
                quantity: i.quantity,
                unit: i.unit,
                estimatedPrice: i.estimatedPrice,
              ))
          .toList(),
    );
    _lists.insert(0, duplicated);
    _activeListId = newId;
    notifyListeners();
    return duplicated;
  }
}
