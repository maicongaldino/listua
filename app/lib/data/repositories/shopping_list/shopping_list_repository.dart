import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../utils/result.dart';

/// Contrato abstrato de Repository (Single Source of Truth) para listas de compras.
abstract class ShoppingListRepository extends ChangeNotifier {
  List<ShoppingList> get lists;
  List<ProductSuggestion> get suggestions;
  List<HistoryEntry> get history;
  String get activeListId;
  ShoppingList get activeList;

  void selectActiveList(String id);

  Future<Result<ShoppingList>> getListById(String id);

  Future<Result<void>> toggleItem({
    required String listId,
    required String itemId,
  });

  Future<Result<ShoppingItem>> addItem({
    required String listId,
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    IconData icon = Icons.shopping_bag_outlined,
  });

  Future<Result<void>> removeItem({
    required String listId,
    required String itemId,
  });

  Future<Result<ShoppingList>> duplicateFromHistory(HistoryEntry entry);
}
