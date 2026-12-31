import 'dart:convert';

import '../../utils/result.dart';
import 'local_storage_service.dart';

class OfflineToggleAction {
  const OfflineToggleAction({required this.listId, required this.itemId, required this.actorName});

  final String listId;
  final String itemId;
  final String actorName;

  Map<String, dynamic> toJson() => {'listId': listId, 'itemId': itemId, 'actorName': actorName};

  static OfflineToggleAction? fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final listId = raw['listId'] as String?;
    final itemId = raw['itemId'] as String?;
    final actorName = (raw['actorName'] as String?) ?? 'Você';
    if (listId == null || listId.isEmpty || itemId == null || itemId.isEmpty) return null;
    return OfflineToggleAction(listId: listId, itemId: itemId, actorName: actorName);
  }
}

/// Fila persistida localmente para manter marcações de itens feitas sem sinal no mercado
/// e reenviar automaticamente assim que a conexão com a API voltar.
class OfflineToggleQueue {
  OfflineToggleQueue({LocalStorageService? storage}) : _storage = storage;

  static const _storageKey = 'listua_offline_toggle_queue_v1';

  final LocalStorageService? _storage;
  final List<OfflineToggleAction> _pending = <OfflineToggleAction>[];
  bool _hydrated = false;

  int get pendingCount => _pending.length;
  bool get hasPending => _pending.isNotEmpty;

  /// Identifica erros de rede/conectividade (sem resposta HTTP do servidor).
  static bool isNetworkError(Exception error) {
    final msg = error.toString();
    return !msg.contains('Listua API respondeu HTTP ');
  }

  Future<void> hydrate() async {
    if (_hydrated || _storage == null) {
      _hydrated = true;
      return;
    }
    _hydrated = true;
    final raw = await _storage.readString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      _pending
        ..clear()
        ..addAll(decoded.map(OfflineToggleAction.fromJson).whereType<OfflineToggleAction>());
    } catch (_) {
      // Ignora payload corrompido
    }
  }

  /// Enfileira um toggle offline. Dois toggles no mesmo item se cancelam mutuamente.
  Future<void> enqueue(OfflineToggleAction action) async {
    final existingIdx = _pending.indexWhere(
      (a) => a.listId == action.listId && a.itemId == action.itemId,
    );
    if (existingIdx != -1) {
      _pending.removeAt(existingIdx);
    } else {
      _pending.add(action);
    }
    await _persist();
  }

  /// Tenta reenviar os toggles pendentes na ordem. Para ao encontrar nova falha de rede.
  Future<int> flush(Future<Result<void>> Function(OfflineToggleAction action) sender) async {
    await hydrate();
    if (_pending.isEmpty) return 0;

    var synced = 0;
    while (_pending.isNotEmpty) {
      final next = _pending.first;
      final res = await sender(next);
      switch (res) {
        case Ok():
          _pending.removeAt(0);
          synced++;
        case Error(:final error):
          if (isNetworkError(error)) {
            await _persist();
            return synced;
          }
          // Erro HTTP definitivo (403/404/etc.): descarta para não travar a fila
          _pending.removeAt(0);
      }
    }
    await _persist();
    return synced;
  }

  Future<void> _persist() async {
    if (_storage == null) return;
    if (_pending.isEmpty) {
      await _storage.remove(_storageKey);
      return;
    }
    await _storage.writeString(_storageKey, jsonEncode(_pending.map((a) => a.toJson()).toList()));
  }
}
