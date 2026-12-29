import 'package:flutter/material.dart';

class CollaboratorModel {
  const CollaboratorModel({
    required this.name,
    required this.initials,
    required this.isShoppingNow,
  });

  final String name;
  final String initials;
  final bool isShoppingNow;
}

class ShoppingItemModel {
  const ShoppingItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.notes,
    this.estimatedPrice,
    this.icon = Icons.shopping_bag_outlined,
    this.isPurchased = false,
    this.purchasedBy,
  });

  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final double? estimatedPrice;
  final IconData icon;
  final bool isPurchased;
  final String? purchasedBy;

  String get quantityLabel {
    final formatted = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$formatted $unit';
  }

  ShoppingItemModel copyWith({
    String? name,
    double? quantity,
    String? unit,
    String? notes,
    double? estimatedPrice,
    bool? isPurchased,
    String? purchasedBy,
  }) {
    return ShoppingItemModel(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      icon: icon,
      isPurchased: isPurchased ?? this.isPurchased,
      purchasedBy: purchasedBy,
    );
  }
}

class ShoppingListModel {
  const ShoppingListModel({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    required this.shareCode,
    required this.items,
    required this.collaborators,
    required this.recentActivity,
    this.budget,
    this.isPlanned = false,
  });

  final String id;
  final String title;
  final String category;
  final IconData icon;
  final String shareCode;
  final List<ShoppingItemModel> items;
  final List<CollaboratorModel> collaborators;
  final String recentActivity;
  final double? budget;
  final bool isPlanned;

  int get totalItems => items.length;
  int get purchasedItems => items.where((i) => i.isPurchased).length;
  double get progress => totalItems == 0 ? 0 : purchasedItems / totalItems;
  double get purchasedTotal => items
      .where((i) => i.isPurchased)
      .fold(0.0, (sum, i) => sum + (i.estimatedPrice ?? 0) * i.quantity);

  ShoppingListModel copyWith({
    String? title,
    List<ShoppingItemModel>? items,
    String? recentActivity,
    bool? isPlanned,
  }) {
    return ShoppingListModel(
      id: id,
      title: title ?? this.title,
      category: category,
      icon: icon,
      shareCode: shareCode,
      items: items ?? this.items,
      collaborators: collaborators,
      recentActivity: recentActivity ?? this.recentActivity,
      budget: budget,
      isPlanned: isPlanned ?? this.isPlanned,
    );
  }
}

class ProductSuggestionModel {
  const ProductSuggestionModel({
    required this.name,
    required this.unit,
    required this.estimatedPrice,
    required this.icon,
  });

  final String name;
  final String unit;
  final double estimatedPrice;
  final IconData icon;
}

class HistoryEntryModel {
  const HistoryEntryModel({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.totalSpent,
    required this.itemsCount,
    required this.items,
  });

  final String id;
  final String title;
  final String dateLabel;
  final double totalSpent;
  final int itemsCount;
  final List<ShoppingItemModel> items;
}
