import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:listua_app/data/repositories/auth/auth_repository_remote.dart';
import 'package:listua_app/data/repositories/shopping_list/shopping_list_repository_remote.dart';
import 'package:listua_app/data/services/listua_api_client.dart';
import 'package:listua_app/utils/result.dart';

void main() {
  group('ListuaApiClient & Repositories Remotos', () {
    test('AuthRepositoryRemote envia OTP, verifica JWT e sincroniza perfil via Bearer', () async {
      String? capturedAuthHeader;

      final mockHttp = MockClient((request) async {
        if (request.url.path == '/auth/v1/otp') {
          return http.Response('{}', 200);
        }
        if (request.url.path == '/auth/v1/verify') {
          return http.Response(
            jsonEncode({
              'access_token': 'jwt-supabase-123',
              'user': {'id': 'supa-user-42', 'email': 'maicon@listua.app'},
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/users/me' && request.method == 'PUT') {
          capturedAuthHeader = request.headers['Authorization'];
          return http.Response(
            jsonEncode({
              'displayName': 'Maicon',
              'authProvider': 'email_otp',
            }),
            200,
          );
        }
        return http.Response('not found', 404);
      });

      late AuthRepositoryRemote authRepo;
      final apiClient = ListuaApiClient(
        baseUrl: 'https://api.listua.app',
        httpClient: mockHttp,
        tokenProvider: () => authRepo.accessToken,
      );

      authRepo = AuthRepositoryRemote(
        supabaseUrl: 'https://proj.supabase.co',
        supabaseAnonKey: 'anon-key-test',
        apiClient: apiClient,
        httpClient: mockHttp,
      );

      final otpRes = await authRepo.requestEmailOtp('maicon@listua.app');
      expect(otpRes, isA<Ok<void>>());

      final verifyRes = await authRepo.verifyEmailOtp(
        email: 'maicon@listua.app',
        code: '123456',
      );
      expect(verifyRes, isA<Ok<bool>>());
      expect(authRepo.accessToken, 'jwt-supabase-123');

      final profileRes = await authRepo.completeEmailProfile(
        email: 'maicon@listua.app',
        displayName: 'Maicon',
      );
      expect(profileRes, isA<Ok>());
      expect(capturedAuthHeader, 'Bearer jwt-supabase-123');
      expect(authRepo.currentUser?.displayName, 'Maicon');
      expect(authRepo.currentUser?.id, 'supa-user-42');
    });

    test('ShoppingListRepositoryRemote faz refresh e rollback otimista quando toggle falha', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/lists' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'lists': [
                {
                  'id': 'list-1',
                  'title': 'Feira Sábado',
                  'category': 'Mercado',
                  'ownerName': 'Maicon',
                  'shareCode': 'LST-111222',
                  'isCompleted': false,
                  'items': [
                    {
                      'id': 'item-1',
                      'name': 'Abacate',
                      'quantity': 2,
                      'unit': 'un',
                      'isPurchased': false,
                    }
                  ],
                }
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/lists/list-1/items/item-1/toggle') {
          return http.Response('server error', 500);
        }
        return http.Response('not found', 404);
      });

      final apiClient = ListuaApiClient(
        baseUrl: 'https://api.listua.app',
        httpClient: mockHttp,
        tokenProvider: () => 'jwt-token',
      );

      final repo = ShoppingListRepositoryRemote(apiClient: apiClient);
      final refreshRes = await repo.refresh();
      expect(refreshRes, isA<Ok>());
      expect(repo.lists.first.title, 'Feira Sábado');
      expect(repo.lists.first.items.first.isPurchased, isFalse);

      // Como o servidor retorna 500, o toggle otimista deve reverter para false.
      final toggleRes = await repo.toggleItem(listId: 'list-1', itemId: 'item-1');
      expect(toggleRes, isA<Error<void>>());
      expect(repo.lists.first.items.first.isPurchased, isFalse);
    });
  });
}
