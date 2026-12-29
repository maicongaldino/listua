import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Evento recebido em tempo real do Supabase Realtime (PostgreSQL Changes).
class RealtimeChangeEvent {
  const RealtimeChangeEvent({
    required this.table,
    required this.eventType,
    required this.record,
  });

  final String table;
  final String eventType;
  final Map<String, dynamic> record;
}

/// Cliente leve de Supabase Realtime (Phoenix Channels v1 sobre WebSocket).
///
/// Funciona em Android, iOS, Web e Desktop sem dependências nativas extras
/// e sem necessidade de RabbitMQ no MVP (ADR-0004).
class SupabaseRealtimeService {
  SupabaseRealtimeService({
    required String supabaseUrl,
    required String supabaseAnonKey,
    WebSocketChannel Function(Uri uri)? channelFactory,
  })  : _supabaseUrl = supabaseUrl.endsWith('/')
            ? supabaseUrl.substring(0, supabaseUrl.length - 1)
            : supabaseUrl,
        _supabaseAnonKey = supabaseAnonKey,
        _channelFactory = channelFactory ?? WebSocketChannel.connect;

  final String _supabaseUrl;
  final String _supabaseAnonKey;
  final WebSocketChannel Function(Uri uri) _channelFactory;

  final _controller = StreamController<RealtimeChangeEvent>.broadcast();
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _heartbeatTimer;
  int _ref = 0;

  Stream<RealtimeChangeEvent> get events => _controller.stream;
  bool get isConnected => _channel != null;

  Uri buildSocketUri() {
    final base = Uri.parse(_supabaseUrl);
    final wsScheme = base.scheme == 'http' ? 'ws' : 'wss';
    return base.replace(
      scheme: wsScheme,
      path: '/realtime/v1/websocket',
      queryParameters: {
        'apikey': _supabaseAnonKey,
        'vsn': '1.0.0',
      },
    );
  }

  /// Conecta ao Supabase Realtime e assina alterações de `shopping_lists` e `shopping_items`.
  void connect({String? accessToken}) {
    if (_channel != null) return;

    final channel = _channelFactory(buildSocketUri());
    _channel = channel;

    _subscription = channel.stream.listen(
      _handleRawMessage,
      onError: (_) => disconnect(),
      onDone: () => disconnect(),
    );

    _sendJoin('realtime:public:shopping_items', accessToken: accessToken);
    _sendJoin('realtime:public:shopping_lists', accessToken: accessToken);

    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      _sendFrame(topic: 'phoenix', event: 'heartbeat', payload: const {});
    });
  }

  void _sendJoin(String topic, {String? accessToken}) {
    _sendFrame(
      topic: topic,
      event: 'phx_join',
      payload: {
        'config': {
          'postgres_changes': [
            {
              'event': '*',
              'schema': 'public',
              'table': topic.split(':').last,
            },
          ],
        },
        if (accessToken != null && accessToken.isNotEmpty) 'access_token': accessToken,
      },
    );
  }

  void _sendFrame({
    required String topic,
    required String event,
    required Map<String, dynamic> payload,
  }) {
    final ch = _channel;
    if (ch == null) return;
    _ref += 1;
    ch.sink.add(
      jsonEncode({
        'topic': topic,
        'event': event,
        'payload': payload,
        'ref': '$_ref',
      }),
    );
  }

  void _handleRawMessage(dynamic raw) {
    final parsed = parsePhoenixMessage(raw);
    if (parsed != null && !_controller.isClosed) {
      _controller.add(parsed);
    }
  }

  /// Faz parse de mensagens Phoenix `postgres_changes` / `INSERT`/`UPDATE`/`DELETE`.
  static RealtimeChangeEvent? parsePhoenixMessage(dynamic raw) {
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final event = decoded['event'] as String?;
      if (event != 'postgres_changes' &&
          event != 'INSERT' &&
          event != 'UPDATE' &&
          event != 'DELETE') {
        return null;
      }

      final payload = decoded['payload'];
      if (payload is! Map<String, dynamic>) return null;

      final data = payload['data'] is Map<String, dynamic>
          ? payload['data'] as Map<String, dynamic>
          : payload;

      final table = (data['table'] as String?) ??
          (decoded['topic'] as String? ?? '').split(':').last;
      final type = (data['type'] as String?) ?? event ?? 'UPDATE';
      final record = (data['record'] as Map<String, dynamic>?) ??
          (data['old_record'] as Map<String, dynamic>?) ??
          const <String, dynamic>{};

      if (table.isEmpty) return null;
      return RealtimeChangeEvent(table: table, eventType: type, record: record);
    } catch (_) {
      return null;
    }
  }

  void disconnect() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
