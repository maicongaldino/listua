import 'dart:typed_data';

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
  bool get isLoading => false;
  int get pendingOfflineCount => 0;
  Stream<InListItemNotice> get itemNotices => const Stream.empty();

  void selectActiveList(String id);

  Future<Result<void>> refreshData() async => const Result.ok(null);

  Future<Result<ShoppingList>> getListById(String id);

  Future<Result<ShoppingList>> createList({
    required String title,
    String category = 'Mercado',
    double? budget,
    bool isPlanned = false,
  });

  Future<Result<ShoppingList>> joinByShareCode(String shareCode);

  Future<Result<void>> deleteList(String listId);

  Future<Result<void>> toggleItem({required String listId, required String itemId});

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
  });

  Future<Result<ShoppingItem>> updateItem({
    required String listId,
    required String itemId,
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    String? photoUrl,
  });

  Future<Result<String>> uploadItemPhoto({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async => Result.error(Exception('Upload de fotos requer conexão com o servidor.'));

  Future<Result<void>> removeItem({required String listId, required String itemId});

  Future<Result<HistoryEntry>> completeList(String listId);

  Future<Result<ShoppingList>> duplicateFromHistory(HistoryEntry entry);
}
