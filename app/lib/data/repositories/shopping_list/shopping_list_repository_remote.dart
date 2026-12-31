import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../domain/models/shopping_models.dart';
import '../../../utils/result.dart';
import '../../services/listua_api_client.dart';
import '../../services/local_storage_service.dart';
import '../../services/offline_toggle_queue.dart';
import '../../services/supabase_realtime_service.dart';
import '../../services/supabase_storage_service.dart';
import 'shopping_list_repository.dart';

/// Implementação remota de [ShoppingListRepository] conectada à `Listua.API`
/// e ao [SupabaseRealtimeService] para sincronização colaborativa ao vivo.
class ShoppingListRepositoryRemote extends ShoppingListRepository {
  ShoppingListRepositoryRemote({
    required ListuaApiClient apiClient,
    SupabaseRealtimeService? realtimeService,
    SupabaseStorageService? storageService,
    LocalStorageService? localStorage,
    this.actorNameProvider,
    this.currentAuthUserIdProvider,
  }) : _api = apiClient,
       _realtime = realtimeService,
       _storage = storageService,
       _offlineQueue = OfflineToggleQueue(storage: localStorage),
       _lists = <ShoppingList>[],
       _suggestions = const <ProductSuggestion>[],
       _history = <HistoryEntry>[],
       _activeListId = '' {
    if (_realtime != null) {
      _realtimeSub = _realtime.events.listen((_) {
        _scheduleRealtimeSync();
      });
    }
  }

  static const _selfEchoWindow = Duration(milliseconds: 1200);

  final ListuaApiClient _api;
  final SupabaseRealtimeService? _realtime;
  final SupabaseStorageService? _storage;
  final OfflineToggleQueue _offlineQueue;
  final String? Function()? actorNameProvider;
  final String? Function()? currentAuthUserIdProvider;
  final StreamController<InListItemNotice> _noticeController =
      StreamController<InListItemNotice>.broadcast();

  @override
  int get pendingOfflineCount => _offlineQueue.pendingCount;

  @override
  Stream<InListItemNotice> get itemNotices => _noticeController.stream;

  StreamSubscription<RealtimeChangeEvent>? _realtimeSub;
  Timer? _debounceTimer;
  int _inFlightMutations = 0;
  DateTime? _lastLocalMutationAt;
  final Set<String> _togglingItemIds = <String>{};

  void _scheduleRealtimeSync() {
    _debounceTimer?.cancel();
    final delay = _shouldIgnoreSelfEcho()
        ? const Duration(milliseconds: 1350)
        : const Duration(milliseconds: 280);
    _debounceTimer = Timer(delay, () {
      if (_inFlightMutations > 0) {
        _scheduleRealtimeSync();
        return;
      }
      refresh(includeHistory: false);
    });
  }

  bool _shouldIgnoreSelfEcho() {
    if (_inFlightMutations > 0) return true;
    final last = _lastLocalMutationAt;
    if (last == null) return false;
    return DateTime.now().difference(last) < _selfEchoWindow;
  }

  void _markMutationStart() {
    _inFlightMutations++;
    _lastLocalMutationAt = DateTime.now();
  }

  void _markMutationEnd() {
    if (_inFlightMutations > 0) _inFlightMutations--;
    _lastLocalMutationAt = DateTime.now();
  }

  List<ShoppingList> _lists;
  final List<ProductSuggestion> _suggestions;
  List<HistoryEntry> _history;
  String _activeListId;
  bool _isLoading = false;
  bool _hasLoadedOnce = false;

  @override
  bool get isLoading => _isLoading && !_hasLoadedOnce;

  /// Inicia a conexão WebSocket do Supabase Realtime.
  void startRealtime({String? accessToken}) {
    _realtime?.connect(accessToken: accessToken);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _realtimeSub?.cancel();
    _realtime?.disconnect();
    _noticeController.close();
    super.dispose();
  }

  @override
  List<ShoppingList> get lists => List.unmodifiable(_lists);

  @override
  List<ProductSuggestion> get suggestions => List.unmodifiable(_suggestions);

  @override
  List<HistoryEntry> get history => List.unmodifiable(_history);

  @override
  String get activeListId => _activeListId;

  static const _emptyListPlaceholder = ShoppingList(
    id: '',
    title: 'Nenhuma lista ativa',
    category: 'Mercado',
    icon: Icons.shopping_cart_outlined,
    shareCode: '',
    recentActivity: '',
    collaborators: [],
    items: [],
  );

  @override
  ShoppingList get activeList {
    if (_lists.isEmpty) return _emptyListPlaceholder;
    return _lists.firstWhere((l) => l.id == _activeListId, orElse: () => _lists.first);
  }

  @override
  void selectActiveList(String id) {
    if (_activeListId == id) return;
    _activeListId = id;
    notifyListeners();
  }

  @override
  Future<Result<void>> refreshData() async {
    final res = await refresh();
    return switch (res) {
      Ok() => const Result.ok(null),
      Error(:final error) => Result.error(error),
    };
  }

  /// Sincroniza listas (e opcionalmente histórico) diretamente do backend ASP.NET Core.
  /// Antes de buscar, tenta reenviar eventuais marcações feitas offline.
  Future<Result<List<ShoppingList>>> refresh({bool includeHistory = true}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _offlineQueue.flush(
        (action) => _api.toggleItem(
          listId: action.listId,
          itemId: action.itemId,
          actorName: action.actorName,
        ),
      );
      final Result<Map<String, dynamic>> listsRes;
      if (includeHistory) {
        final results = await Future.wait([_api.getAllLists(), _api.getHistory()]);
        listsRes = results[0];
        final historyRes = results[1];
        if (historyRes case Ok(:final value)) {
          _applyRemoteHistory(value);
        }
      } else {
        listsRes = await _api.getAllLists();
      }
      return switch (listsRes) {
        Ok(:final value) => _applyRemoteLists(value),
        Error(:final error) => Result.error(error),
      };
    } finally {
      _isLoading = false;
      _hasLoadedOnce = true;
      notifyListeners();
    }
  }

  /// Sincroniza apenas o histórico de compras do usuário autenticado.
  Future<Result<List<HistoryEntry>>> refreshHistory() async {
    final res = await _api.getHistory();
    return switch (res) {
      Ok(:final value) => () {
        _applyRemoteHistory(value);
        notifyListeners();
        return Result.ok(history);
      }(),
      Error(:final error) => Result.error(error),
    };
  }

  void _applyRemoteHistory(Map<String, dynamic> payload) {
    final rawEntries = (payload['entries'] as List<dynamic>?) ?? const [];
    _history = rawEntries.whereType<Map<String, dynamic>>().map(_mapHistoryEntry).toList();
  }

  HistoryEntry _mapHistoryEntry(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(
          (i) => ShoppingItem(
            id: (i['id'] ?? '${i['name']}-${i['quantity']}').toString(),
            name: (i['name'] as String?) ?? '',
            quantity: (i['quantity'] as num?)?.toDouble() ?? 1,
            unit: (i['unit'] as String?) ?? 'un',
            notes: i['notes'] as String?,
            estimatedPrice: (i['estimatedPrice'] as num?)?.toDouble(),
          ),
        )
        .toList();

    final completedAtRaw = json['completedAtUtc'] as String?;
    final completedAt = completedAtRaw != null
        ? DateTime.tryParse(completedAtRaw)?.toLocal() ?? DateTime.now()
        : DateTime.now();

    return HistoryEntry(
      id: json['id'].toString(),
      title: (json['title'] as String?) ?? 'Compra',
      dateLabel: _formatDateLabel(completedAt),
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0,
      itemsCount: (json['itemsCount'] as num?)?.toInt() ?? items.length,
      items: items,
    );
  }

  static String _formatDateLabel(DateTime dt) {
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  Result<List<ShoppingList>> _applyRemoteLists(Map<String, dynamic> payload) {
    final previousById = {for (final l in _lists) l.id: l};
    final rawLists = (payload['lists'] as List<dynamic>?) ?? const [];
    final parsed = rawLists.whereType<Map<String, dynamic>>().map(_mapList).toList();

    // Emite notificação curta in-list para participantes quando o dono adiciona produto novo
    if (_hasLoadedOnce) {
      final currentUserId = currentAuthUserIdProvider?.call();
      final currentActor = (actorNameProvider?.call() ?? '').trim().toLowerCase();

      for (final updated in parsed) {
        if (updated.collaborators.length <= 1) continue;
        final prev = previousById[updated.id];
        if (prev == null) continue;
        final prevItemIds = prev.items.map((i) => i.id).toSet();

        for (final item in updated.items) {
          if (prevItemIds.contains(item.id)) continue;
          final addedByOwner =
              (updated.ownerAuthUserId != null &&
                  item.addedByAuthUserId == updated.ownerAuthUserId) ||
              (item.addedBy != null &&
                  updated.collaborators.any(
                    (c) => c.isOwner && c.name.toLowerCase() == item.addedBy!.toLowerCase(),
                  ));
          final isCurrentUser =
              (currentUserId != null &&
                  item.addedByAuthUserId != null &&
                  currentUserId == item.addedByAuthUserId) ||
              (currentActor.isNotEmpty &&
                  item.addedBy != null &&
                  currentActor == item.addedBy!.trim().toLowerCase());

          if (addedByOwner && !isCurrentUser) {
            final ownerName =
                item.addedBy ??
                updated.collaborators
                    .firstWhere((c) => c.isOwner, orElse: () => updated.collaborators.first)
                    .name;
            _noticeController.add(
              InListItemNotice(listId: updated.id, itemName: item.name, authorName: ownerName),
            );
          }
        }
      }
    }

    _lists = parsed;
    if (_lists.isEmpty) {
      _activeListId = '';
    } else if (!_lists.any((l) => l.id == _activeListId)) {
      _activeListId = _lists.first.id;
    }
    notifyListeners();
    return Result.ok(lists);
  }

  ShoppingList _mapList(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    final items = rawItems.whereType<Map<String, dynamic>>().map(_mapItem).toList();
    final ownerName = (json['ownerName'] as String?) ?? 'Você';
    final ownerAuthUserId = json['ownerAuthUserId'] as String?;
    final category = (json['category'] as String?) ?? 'Mercado';

    final rawParticipants = (json['participants'] as List<dynamic>?) ?? const [];
    final participants = rawParticipants
        .whereType<Map<String, dynamic>>()
        .map((p) {
          final name = (p['displayName'] as String?) ?? 'Participante';
          final role = (p['role'] as String?) ?? 'participant';
          return Collaborator(
            name: name,
            initials: _initials(name),
            isShoppingNow: true,
            role: role,
          );
        })
        .toList();

    return ShoppingList(
      id: json['id'].toString(),
      title: (json['title'] as String?) ?? 'Lista',
      category: category,
      icon: _iconForCategory(category),
      shareCode: (json['shareCode'] as String?) ?? 'LST-000000',
      budget: (json['budgetAmount'] as num?)?.toDouble(),
      ownerAuthUserId: ownerAuthUserId,
      isPlanned:
          (json['isCompleted'] as bool?) == false &&
          items.every((i) => !i.isPurchased) &&
          items.isEmpty,
      recentActivity: 'Sincronizado com o servidor',
      collaborators: participants.isNotEmpty
          ? participants
          : [
              Collaborator(
                name: ownerName,
                initials: _initials(ownerName),
                isShoppingNow: true,
                role: 'owner',
              ),
            ],
      items: items,
    );
  }

  ShoppingItem _mapItem(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'].toString(),
      name: (json['name'] as String?) ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unit: (json['unit'] as String?) ?? 'un',
      notes: json['notes'] as String?,
      estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble(),
      photoUrl: json['photoUrl'] as String?,
      barcode: json['barcode'] as String?,
      isPurchased: (json['isPurchased'] as bool?) ?? false,
      purchasedBy: json['purchasedBy'] as String?,
      addedBy: json['addedBy'] as String?,
      addedByAuthUserId: json['addedByAuthUserId'] as String?,
    );
  }

  @override
  Future<Result<ShoppingList>> getListById(String id) async {
    final match = _lists.where((l) => l.id == id);
    if (match.isEmpty) {
      return Result.error(Exception('Lista não encontrada: $id'));
    }
    return Result.ok(match.first);
  }

  @override
  Future<Result<void>> toggleItem({required String listId, required String itemId}) async {
    if (_togglingItemIds.contains(itemId)) {
      return const Result.ok(null);
    }
    _togglingItemIds.add(itemId);
    _markMutationStart();

    final previous = _lists;
    final actor = actorNameProvider?.call() ?? 'Você';

    // Atualização otimista para resposta instantânea no Modo Mercado
    _lists = _lists.map((list) {
      if (list.id != listId) return list;
      final updatedItems = list.items.map((item) {
        if (item.id != itemId) return item;
        final nextPurchased = !item.isPurchased;
        return item.copyWith(isPurchased: nextPurchased, purchasedBy: nextPurchased ? actor : null);
      }).toList();
      return list.copyWith(
        items: updatedItems,
        isPlanned: false,
        recentActivity: '$actor atualizou um item agora',
      );
    }).toList();
    notifyListeners();

    try {
      final res = await _api.toggleItem(listId: listId, itemId: itemId, actorName: actor);
      if (res case Error(:final error)) {
        if (OfflineToggleQueue.isNetworkError(error)) {
          await _offlineQueue.enqueue(
            OfflineToggleAction(listId: listId, itemId: itemId, actorName: actor),
          );
          notifyListeners();
          return const Result.ok(null);
        }
        _lists = previous;
        notifyListeners();
        return Result.error(error);
      }
      return const Result.ok(null);
    } finally {
      _togglingItemIds.remove(itemId);
      _markMutationEnd();
    }
  }

  @override
  Future<Result<String>> uploadItemPhoto({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async {
    final storage = _storage;
    if (storage == null) {
      return Result.error(Exception('Storage não configurado neste ambiente.'));
    }
    return storage.uploadItemPhoto(bytes: bytes, fileName: fileName, mimeType: mimeType);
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
      return Result.error(Exception('Informe o nome do produto.'));
    }

    _markMutationStart();
    try {
      final actor = actorNameProvider?.call();
      final res = await _api.addItem(
        listId: listId,
        name: trimmed,
        quantity: quantity,
        unit: unit,
        notes: notes,
        estimatedPrice: estimatedPrice,
        photoUrl: photoUrl,
        barcode: barcode,
        addedBy: actor,
      );

      return switch (res) {
        Ok(:final value) => () {
          final created = ShoppingItem(
            id: (value['itemId'] ?? value['id'] ?? DateTime.now().microsecondsSinceEpoch)
                .toString(),
            name: trimmed,
            quantity: quantity,
            unit: unit,
            notes: notes,
            estimatedPrice: estimatedPrice,
            photoUrl: photoUrl,
            barcode: barcode,
            icon: icon,
          );
          _lists = _lists.map((list) {
            if (list.id != listId) return list;
            return list.copyWith(
              items: [created, ...list.items],
              recentActivity: 'Você adicionou $trimmed agora',
            );
          }).toList();
          notifyListeners();
          return Result.ok(created);
        }(),
        Error(:final error) => Result.error(error),
      };
    } finally {
      _markMutationEnd();
    }
  }

  @override
  Future<Result<void>> removeItem({required String listId, required String itemId}) async {
    _markMutationStart();
    final previous = _lists;
    String? removedPhotoUrl;
    _lists = _lists.map((list) {
      if (list.id != listId) return list;
      for (final i in list.items) {
        if (i.id == itemId) removedPhotoUrl = i.photoUrl;
      }
      return list.copyWith(
        items: list.items.where((i) => i.id != itemId).toList(),
        recentActivity: 'Você removeu um item',
      );
    }).toList();
    notifyListeners();

    try {
      final res = await _api.removeItem(listId: listId, itemId: itemId);
      if (res case Error(:final error)) {
        _lists = previous;
        notifyListeners();
        return Result.error(error);
      }
      if (removedPhotoUrl != null && removedPhotoUrl!.isNotEmpty) {
        unawaited(_storage?.deleteItemPhoto(removedPhotoUrl!));
      }
      return const Result.ok(null);
    } finally {
      _markMutationEnd();
    }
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

    final res = await _api.createList(
      title: trimmed,
      category: category,
      budgetAmount: budget,
      ownerName: actorNameProvider?.call(),
    );

    return switch (res) {
      Ok(:final value) => () {
        final actor = actorNameProvider?.call() ?? 'Você';
        final created = ShoppingList(
          id: (value['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
          title: (value['title'] as String?) ?? trimmed,
          category: category,
          icon: _iconForCategory(category),
          shareCode: (value['shareCode'] as String?) ?? 'LST-000000',
          budget: budget,
          isPlanned: isPlanned,
          recentActivity: 'Criada agora',
          collaborators: [
            Collaborator(name: actor, initials: _initials(actor), isShoppingNow: true),
          ],
          items: const [],
        );
        _lists = [created, ..._lists];
        _activeListId = created.id;
        notifyListeners();
        return Result.ok(created);
      }(),
      Error(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<void>> deleteList(String listId) async {
    final previous = _lists;
    _lists = _lists.where((l) => l.id != listId).toList();
    if (_lists.isNotEmpty && !_lists.any((l) => l.id == _activeListId)) {
      _activeListId = _lists.first.id;
    }
    notifyListeners();

    final res = await _api.deleteList(listId);
    if (res case Error(:final error)) {
      _lists = previous;
      notifyListeners();
      return Result.error(error);
    }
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

    final res = await _api.updateItem(
      listId: listId,
      itemId: itemId,
      name: trimmed,
      quantity: quantity,
      unit: unit,
      notes: notes,
      estimatedPrice: estimatedPrice,
      photoUrl: photoUrl,
    );

    return switch (res) {
      Ok() => () {
        ShoppingItem? updated;
        _lists = _lists.map((list) {
          if (list.id != listId) return list;
          final items = list.items.map((item) {
            if (item.id != itemId) return item;
            updated = item.copyWith(
              name: trimmed,
              quantity: quantity,
              unit: unit,
              notes: notes,
              estimatedPrice: estimatedPrice,
              photoUrl: photoUrl,
            );
            return updated!;
          }).toList();
          return list.copyWith(items: items, recentActivity: 'Você editou $trimmed');
        }).toList();
        notifyListeners();
        return Result.ok(
          updated ??
              ShoppingItem(
                id: itemId,
                name: trimmed,
                quantity: quantity,
                unit: unit,
                notes: notes,
                estimatedPrice: estimatedPrice,
                photoUrl: photoUrl,
              ),
        );
      }(),
      Error(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<HistoryEntry>> completeList(String listId) async {
    if (!_lists.any((l) => l.id == listId)) {
      return Result.error(Exception('Lista não encontrada'));
    }

    _markMutationStart();
    try {
      final res = await _api.completeList(listId);
      return switch (res) {
        Ok(:final value) => () {
          final entry = _mapHistoryEntry(value);
          _history = [entry, ..._history.where((h) => h.id != entry.id)];
          _lists = _lists.map((l) {
            if (l.id != listId) return l;
            return l.copyWith(
              items: l.items.map((i) => i.copyWith(isPurchased: false, purchasedBy: null)).toList(),
              isPlanned: true,
              recentActivity: 'Finalizada em ${entry.dateLabel}',
            );
          }).toList();
          notifyListeners();
          return Result.ok(entry);
        }(),
        Error(:final error) => Result.error(error),
      };
    } finally {
      _markMutationEnd();
    }
  }

  /// Registra participação via código de convite (`POST /api/v1/lists/invite/{code}/join`) com fallback para GET.
  @override
  Future<Result<ShoppingList>> joinByShareCode(String shareCode) async {
    final displayName = actorNameProvider?.call() ?? 'Convidado';
    var res = await _api.joinListByShareCode(shareCode: shareCode, displayName: displayName);
    if (res is Error<Map<String, dynamic>>) {
      res = await _api.getListByShareCode(shareCode);
    }
    return switch (res) {
      Ok(:final value) => () {
        final invited = _mapList(value);
        _lists = [invited, ..._lists.where((l) => l.id != invited.id)];
        _activeListId = invited.id;
        notifyListeners();
        return Result.ok(invited);
      }(),
      Error(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<ShoppingList>> duplicateFromHistory(HistoryEntry entry) async {
    _markMutationStart();
    try {
      final res = await _api.duplicateFromHistory(
        historyId: entry.id,
        newTitle: '${entry.title} (Nova)',
        ownerName: actorNameProvider?.call(),
      );

      return switch (res) {
        Ok(:final value) => () {
          final created = _mapList(value);
          _lists = [created, ..._lists.where((l) => l.id != created.id)];
          _activeListId = created.id;
          notifyListeners();
          return Result.ok(created);
        }(),
        Error(:final error) => Result.error(error),
      };
    } finally {
      _markMutationEnd();
    }
  }

  static IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('evento') || lower.contains('churrasco')) {
      return Icons.local_fire_department_outlined;
    }
    if (lower.contains('farm') || lower.contains('cuidado')) {
      return Icons.medical_services_outlined;
    }
    return Icons.shopping_cart_outlined;
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'LT';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
