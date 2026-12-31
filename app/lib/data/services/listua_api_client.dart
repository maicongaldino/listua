import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../utils/result.dart';

/// Cliente HTTP da API Listua (ASP.NET Core Minimal API).
///
/// Envia automaticamente `Authorization: Bearer <token>` quando o usuário está
/// autenticado via Supabase Auth, ou `X-Auth-User-Id` em ambiente de desenvolvimento.
class ListuaApiClient {
  ListuaApiClient({
    required String baseUrl,
    http.Client? httpClient,
    this.tokenProvider,
    this.devUserIdProvider,
  }) : _baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl,
       _http = httpClient ?? http.Client();

  final String _baseUrl;
  final http.Client _http;
  final String? Function()? tokenProvider;
  final String? Function()? devUserIdProvider;

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final token = tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    } else {
      final devUserId = devUserIdProvider?.call();
      if (devUserId != null && devUserId.isNotEmpty) {
        headers['X-Auth-User-Id'] = devUserId;
      }
    }

    return headers;
  }

  Future<Result<Map<String, dynamic>>> getAllLists() async {
    return _send(() => _http.get(Uri.parse('$_baseUrl/api/v1/lists'), headers: _headers()));
  }

  Future<Result<Map<String, dynamic>>> createList({
    required String title,
    String category = 'Mercado',
    double? budgetAmount,
    String? ownerName,
  }) async {
    return _send(
      () => _http.post(
        Uri.parse('$_baseUrl/api/v1/lists'),
        headers: _headers(),
        body: jsonEncode({
          'title': title,
          'category': category,
          if (budgetAmount != null) 'budgetAmount': budgetAmount,
          if (ownerName != null) 'ownerName': ownerName,
        }),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> addItem({
    required String listId,
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    String? photoUrl,
    String? barcode,
    String? addedBy,
  }) async {
    return _send(
      () => _http.post(
        Uri.parse('$_baseUrl/api/v1/lists/$listId/items'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'quantity': quantity,
          'unit': unit,
          if (notes != null) 'notes': notes,
          if (estimatedPrice != null) 'estimatedPrice': estimatedPrice,
          if (photoUrl != null) 'photoUrl': photoUrl,
          if (barcode != null) 'barcode': barcode,
          if (addedBy != null) 'addedBy': addedBy,
        }),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> deleteList(String listId) async {
    return _send(
      () => _http.delete(Uri.parse('$_baseUrl/api/v1/lists/$listId'), headers: _headers()),
    );
  }

  Future<Result<Map<String, dynamic>>> updateItem({
    required String listId,
    required String itemId,
    required String name,
    double quantity = 1,
    String unit = 'un',
    String? notes,
    double? estimatedPrice,
    String? photoUrl,
  }) async {
    return _send(
      () => _http.put(
        Uri.parse('$_baseUrl/api/v1/lists/$listId/items/$itemId'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'quantity': quantity,
          'unit': unit,
          if (notes != null) 'notes': notes,
          if (estimatedPrice != null) 'estimatedPrice': estimatedPrice,
          if (photoUrl != null) 'photoUrl': photoUrl,
        }),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> toggleItem({
    required String listId,
    required String itemId,
    String? actorName,
  }) async {
    return _send(
      () => _http.patch(
        Uri.parse('$_baseUrl/api/v1/lists/$listId/items/$itemId/toggle'),
        headers: _headers(),
        body: jsonEncode({if (actorName != null) 'actorName': actorName}),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> removeItem({
    required String listId,
    required String itemId,
  }) async {
    return _send(
      () => _http.delete(
        Uri.parse('$_baseUrl/api/v1/lists/$listId/items/$itemId'),
        headers: _headers(),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> getListByShareCode(String shareCode) async {
    final normalized = Uri.encodeComponent(shareCode.trim().toUpperCase());
    return _send(
      () => _http.get(Uri.parse('$_baseUrl/api/v1/lists/invite/$normalized'), headers: _headers()),
    );
  }

  Future<Result<Map<String, dynamic>>> joinListByShareCode({
    required String shareCode,
    required String displayName,
  }) async {
    final normalized = Uri.encodeComponent(shareCode.trim().toUpperCase());
    return _send(
      () => _http.post(
        Uri.parse('$_baseUrl/api/v1/lists/invite/$normalized/join'),
        headers: _headers(),
        body: jsonEncode({'displayName': displayName}),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> duplicateList({
    required String listId,
    String? newTitle,
  }) async {
    return _send(
      () => _http.post(
        Uri.parse('$_baseUrl/api/v1/lists/$listId/duplicate'),
        headers: _headers(),
        body: jsonEncode({if (newTitle != null) 'newTitle': newTitle}),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> completeList(String listId) async {
    return _send(
      () => _http.post(Uri.parse('$_baseUrl/api/v1/lists/$listId/complete'), headers: _headers()),
    );
  }

  Future<Result<Map<String, dynamic>>> getHistory() async {
    return _send(() => _http.get(Uri.parse('$_baseUrl/api/v1/history'), headers: _headers()));
  }

  Future<Result<Map<String, dynamic>>> duplicateFromHistory({
    required String historyId,
    String? newTitle,
    String? ownerName,
  }) async {
    return _send(
      () => _http.post(
        Uri.parse('$_baseUrl/api/v1/history/$historyId/duplicate'),
        headers: _headers(),
        body: jsonEncode({
          if (newTitle != null) 'newTitle': newTitle,
          if (ownerName != null) 'ownerName': ownerName,
        }),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> getMyProfile() async {
    return _send(() => _http.get(Uri.parse('$_baseUrl/api/v1/users/me'), headers: _headers()));
  }

  Future<Result<Map<String, dynamic>>> upsertMyProfile({
    required String displayName,
    String? email,
    String authProvider = 'google',
    String? avatarUrl,
    String? themePreference,
    bool? reducedMotion,
    bool? notificationsEnabled,
    String? acceptedTermsVersion,
  }) async {
    return _send(
      () => _http.put(
        Uri.parse('$_baseUrl/api/v1/users/me'),
        headers: _headers(),
        body: jsonEncode({
          'displayName': displayName,
          if (email != null) 'email': email,
          'authProvider': authProvider,
          if (avatarUrl != null) 'avatarUrl': avatarUrl,
          if (themePreference != null) 'themePreference': themePreference,
          if (reducedMotion != null) 'reducedMotion': reducedMotion,
          if (notificationsEnabled != null) 'notificationsEnabled': notificationsEnabled,
          if (acceptedTermsVersion != null) 'acceptedTermsVersion': acceptedTermsVersion,
        }),
      ),
    );
  }

  Future<Result<Map<String, dynamic>>> deleteMyProfile() async {
    return _send(() => _http.delete(Uri.parse('$_baseUrl/api/v1/users/me'), headers: _headers()));
  }

  Future<Result<Map<String, dynamic>>> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return const Result.ok(<String, dynamic>{});
        }
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return Result.ok(decoded);
        }
        return Result.ok(<String, dynamic>{'data': decoded});
      }
      return Result.error(
        Exception('Listua API respondeu HTTP ${response.statusCode}: ${response.body}'),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
  }
}
