import 'package:flutter/material.dart';

@immutable
class Collaborator {
  const Collaborator({
    required this.name,
    required this.initials,
    required this.isShoppingNow,
    this.role = 'participant',
  });

  final String name;
  final String initials;
  final bool isShoppingNow;
  final String role;

  bool get isOwner => role == 'owner';
}

@immutable
class InListItemNotice {
  const InListItemNotice({
    required this.listId,
    required this.itemName,
    required this.authorName,
  });

  final String listId;
  final String itemName;
  final String authorName;
}

@immutable
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.notes,
    this.estimatedPrice,
    this.photoUrl,
    this.barcode,
    this.icon = Icons.shopping_bag_outlined,
    this.isPurchased = false,
    this.purchasedBy,
    this.addedBy,
    this.addedByAuthUserId,
  });

  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final double? estimatedPrice;
  final String? photoUrl;
  final String? barcode;
  final IconData icon;
  final bool isPurchased;
  final String? purchasedBy;
  final String? addedBy;
  final String? addedByAuthUserId;

  String get quantityLabel {
    final formatted = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$formatted $unit';
  }

  ShoppingItem copyWith({
    String? name,
    double? quantity,
    String? unit,
    String? notes,
    double? estimatedPrice,
    String? photoUrl,
    String? barcode,
    bool? isPurchased,
    String? purchasedBy,
  }) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      photoUrl: photoUrl ?? this.photoUrl,
      barcode: barcode ?? this.barcode,
      icon: icon,
      isPurchased: isPurchased ?? this.isPurchased,
      purchasedBy: purchasedBy,
      addedBy: addedBy,
      addedByAuthUserId: addedByAuthUserId,
    );
  }
}

@immutable
class ShoppingList {
  const ShoppingList({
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
    this.ownerAuthUserId,
  });

  final String id;
  final String title;
  final String category;
  final IconData icon;
  final String shareCode;
  final List<ShoppingItem> items;
  final List<Collaborator> collaborators;
  final String recentActivity;
  final double? budget;
  final bool isPlanned;
  final String? ownerAuthUserId;

  int get totalItems => items.length;
  int get purchasedItems => items.where((i) => i.isPurchased).length;
  double get progress => totalItems == 0 ? 0 : purchasedItems / totalItems;
  double get purchasedTotal => items
      .where((i) => i.isPurchased)
      .fold(0.0, (sum, i) => sum + (i.estimatedPrice ?? 0) * i.quantity);

  ShoppingList copyWith({
    String? title,
    List<ShoppingItem>? items,
    String? recentActivity,
    bool? isPlanned,
  }) {
    return ShoppingList(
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
      ownerAuthUserId: ownerAuthUserId,
    );
  }
}

@immutable
class ProductSuggestion {
  const ProductSuggestion({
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

@immutable
class HistoryEntry {
  const HistoryEntry({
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
  final List<ShoppingItem> items;
}

@immutable
class UserPreferences {
  const UserPreferences({
    this.themeMode = ThemeMode.dark,
    this.reducedMotion = false,
    this.notificationsEnabled = true,
    this.largeText = false,
  });

  final ThemeMode themeMode;
  final bool reducedMotion;
  final bool notificationsEnabled;
  final bool largeText;

  UserPreferences copyWith({
    ThemeMode? themeMode,
    bool? reducedMotion,
    bool? notificationsEnabled,
    bool? largeText,
  }) {
    return UserPreferences(
      themeMode: themeMode ?? this.themeMode,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      largeText: largeText ?? this.largeText,
    );
  }
}
