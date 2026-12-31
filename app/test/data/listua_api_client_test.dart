import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:listua_app/data/repositories/auth/auth_repository_remote.dart';
import 'package:listua_app/data/repositories/preferences/preferences_repository.dart';
import 'package:listua_app/data/repositories/shopping_list/shopping_list_repository_remote.dart';
import 'package:listua_app/data/services/barcode_lookup_service.dart';
import 'package:listua_app/data/services/listua_api_client.dart';
import 'package:listua_app/data/services/local_storage_service.dart';
import 'package:listua_app/data/services/supabase_realtime_service.dart';
import 'package:listua_app/data/services/supabase_storage_service.dart';
import 'package:listua_app/utils/result.dart';

void main() {
  group('ListuaApiClient & Repositories Remotos', () {
    test(
      'AuthRepositoryRemote envia OTP, verifica JWT, sincroniza perfil e exclui conta LGPD',
      () async {
        String? capturedAuthHeader;
        var deletedOnServer = false;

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
              jsonEncode({'displayName': 'Maicon', 'authProvider': 'email_otp'}),
              200,
            );
          }
          if (request.url.path == '/api/v1/users/me' && request.method == 'DELETE') {
            deletedOnServer = true;
            return http.Response('', 204);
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

        final verifyRes = await authRepo.verifyEmailOtp(email: 'maicon@listua.app', code: '123456');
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

        // Exclusão definitiva LGPD
        final delRes = await authRepo.deleteAccount();
        expect(delRes, isA<Ok<void>>());
        expect(deletedOnServer, isTrue);
        expect(authRepo.currentUser, isNull);
      },
    );

    test(
      'ShoppingListRepositoryRemote faz refresh, joinByShareCode, removeItem e rollback',
      () async {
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
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/lists/invite/LST-999888' && request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'id': 'list-convite',
                'title': 'Churrasco Família',
                'category': 'Evento',
                'ownerName': 'Ana',
                'shareCode': 'LST-999888',
                'isCompleted': false,
                'items': [],
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/lists/list-1/items/item-1' &&
              request.method == 'DELETE') {
            return http.Response('', 204);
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

        // Remoção real via DELETE
        final removeRes = await repo.removeItem(listId: 'list-1', itemId: 'item-1');
        expect(removeRes, isA<Ok<void>>());
        expect(repo.lists.first.items, isEmpty);

        // Entrada por convite WhatsApp
        final inviteRes = await repo.joinByShareCode('lst-999888');
        expect(inviteRes, isA<Ok>());
        expect(repo.activeList.title, 'Churrasco Família');
      },
    );

    test(
      'ShoppingListRepositoryRemote persiste histórico em /complete, carrega /history e duplica via API',
      () async {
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
                        'name': 'Café',
                        'quantity': 2,
                        'unit': 'pct',
                        'estimatedPrice': 15.0,
                        'isPurchased': true,
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/history' && request.method == 'GET') {
            return http.Response(jsonEncode({'entries': []}), 200);
          }
          if (request.url.path == '/api/v1/lists/list-1/complete' && request.method == 'POST') {
            return http.Response(
              jsonEncode({
                'id': 'hist-99',
                'sourceListId': 'list-1',
                'title': 'Feira Sábado',
                'category': 'Mercado',
                'totalSpent': 30.0,
                'itemsCount': 1,
                'completedAtUtc': '2026-12-30T22:00:00Z',
                'items': [
                  {'name': 'Café', 'quantity': 2, 'unit': 'pct', 'estimatedPrice': 15.0},
                ],
              }),
              201,
            );
          }
          if (request.url.path == '/api/v1/history/hist-99/duplicate' && request.method == 'POST') {
            return http.Response(
              jsonEncode({
                'id': 'list-dup-1',
                'title': 'Feira Sábado (Nova)',
                'category': 'Mercado',
                'ownerName': 'Maicon',
                'shareCode': 'LST-777888',
                'isCompleted': false,
                'items': [
                  {
                    'id': 'item-dup-1',
                    'name': 'Café',
                    'quantity': 2,
                    'unit': 'pct',
                    'estimatedPrice': 15.0,
                    'isPurchased': false,
                  },
                ],
              }),
              201,
            );
          }
          return http.Response('not found', 404);
        });

        final apiClient = ListuaApiClient(
          baseUrl: 'https://api.listua.app',
          httpClient: mockHttp,
          tokenProvider: () => 'jwt-token',
        );

        final repo = ShoppingListRepositoryRemote(apiClient: apiClient);
        await repo.refresh();

        final completeRes = await repo.completeList('list-1');
        expect(completeRes, isA<Ok>());
        expect(repo.history, hasLength(1));
        expect(repo.history.first.id, 'hist-99');
        expect(repo.lists.first.items.first.isPurchased, isFalse);

        final dupRes = await repo.duplicateFromHistory(repo.history.first);
        expect(dupRes, isA<Ok>());
        expect(repo.activeList.id, 'list-dup-1');
        expect(repo.activeList.title, 'Feira Sábado (Nova)');
        expect(repo.activeList.items.first.name, 'Café');
      },
    );

    test('SupabaseRealtimeService gera URI wss correta e faz parse de postgres_changes', () {
      final service = SupabaseRealtimeService(
        supabaseUrl: 'https://abc.supabase.co',
        supabaseAnonKey: 'anon-123',
      );

      expect(
        service.buildSocketUri().toString(),
        'wss://abc.supabase.co/realtime/v1/websocket?apikey=anon-123&vsn=1.0.0',
      );

      final parsed = SupabaseRealtimeService.parsePhoenixMessage(
        jsonEncode({
          'topic': 'realtime:public:shopping_items',
          'event': 'postgres_changes',
          'payload': {
            'data': {
              'table': 'shopping_items',
              'type': 'UPDATE',
              'record': {'Id': 'item-1', 'IsPurchased': true},
            },
          },
        }),
      );

      expect(parsed, isNotNull);
      expect(parsed!.table, 'shopping_items');
      expect(parsed.eventType, 'UPDATE');
      expect(parsed.record['IsPurchased'], isTrue);
      service.dispose();
    });

    test(
      'AuthRepositoryRemote conclui Google OAuth callback e restaura sessão persistida no PWA',
      () async {
        final storage = InMemoryStorageService();
        final mockHttp = MockClient((request) async {
          if (request.url.path == '/auth/v1/user') {
            return http.Response(
              jsonEncode({
                'id': 'google-uid-77',
                'email': 'maicon@gmail.com',
                'user_metadata': {'full_name': 'Maicon Galdino', 'avatar_url': 'https://img/a.png'},
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/users/me' && request.method == 'PUT') {
            return http.Response(jsonEncode({'displayName': 'Maicon'}), 200);
          }
          return http.Response('not found', 404);
        });

        late AuthRepositoryRemote auth1;
        final api1 = ListuaApiClient(
          baseUrl: 'https://api.listua.app',
          httpClient: mockHttp,
          tokenProvider: () => auth1.accessToken,
        );
        auth1 = AuthRepositoryRemote(
          supabaseUrl: 'https://proj.supabase.co',
          supabaseAnonKey: 'anon-key',
          apiClient: api1,
          httpClient: mockHttp,
          storage: storage,
          oauthRedirectUrl: 'https://app.listua.app',
        );

        expect(
          auth1.buildOAuthAuthorizeUri('google').toString(),
          'https://proj.supabase.co/auth/v1/authorize?provider=google&redirect_to=https%3A%2F%2Fapp.listua.app',
        );

        final callbackRes = await auth1.completeOAuthCallback(
          Uri.parse('https://app.listua.app/#access_token=jwt-google-999&token_type=bearer'),
        );
        expect(callbackRes, isA<Ok>());
        expect(auth1.currentUser?.displayName, 'Maicon');

        // Simula reabertura do PWA no iPhone com nova instância
        final auth2 = AuthRepositoryRemote(
          supabaseUrl: 'https://proj.supabase.co',
          supabaseAnonKey: 'anon-key',
          apiClient: api1,
          httpClient: mockHttp,
          storage: storage,
        );
        await auth2.restoreSession();
        expect(auth2.isAuthenticated, isTrue);
        expect(auth2.accessToken, 'jwt-google-999');
        expect(auth2.currentUser?.displayName, 'Maicon');
      },
    );

    test('PreferencesRepositoryLocal persiste e hidrata tema claro e movimento reduzido', () async {
      final storage = InMemoryStorageService();
      final prefs1 = PreferencesRepositoryLocal(storage: storage);
      prefs1.setThemeMode(ThemeMode.light);
      prefs1.setReducedMotion(true);

      final prefs2 = PreferencesRepositoryLocal(storage: storage);
      await prefs2.hydrate();
      expect(prefs2.preferences.themeMode, ThemeMode.light);
      expect(prefs2.preferences.reducedMotion, isTrue);
    });

    test('SupabaseStorageService valida tamanho/tipo e envia foto para item-photos', () async {
      String? uploadedPath;
      final mockHttp = MockClient((request) async {
        uploadedPath = request.url.path;
        return http.Response('{"Key":"item-photos/u1/foto.jpg"}', 200);
      });

      final service = SupabaseStorageService(
        supabaseUrl: 'https://proj.supabase.co',
        supabaseAnonKey: 'anon-123',
        tokenProvider: () => 'jwt-token',
        userIdProvider: () => 'user-42',
        httpClient: mockHttp,
      );

      // Rejeita formato inválido
      final invalidMime = await service.uploadItemPhoto(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'doc.pdf',
        mimeType: 'application/pdf',
      );
      expect(invalidMime, isA<Error<String>>());

      // Rejeita arquivo > 5 MB
      final tooLarge = await service.uploadItemPhoto(
        bytes: Uint8List(SupabaseStorageService.maxBytes + 1),
        fileName: 'grande.jpg',
        mimeType: 'image/jpeg',
      );
      expect(tooLarge, isA<Error<String>>());

      // Envia JPG válido
      final ok = await service.uploadItemPhoto(
        bytes: Uint8List.fromList([255, 216, 255]),
        fileName: 'azeite.jpg',
        mimeType: 'image/jpeg',
      );
      expect(ok, isA<Ok<String>>());
      expect(uploadedPath, startsWith('/storage/v1/object/item-photos/user-42/'));
      expect(
        (ok as Ok<String>).value,
        startsWith('https://proj.supabase.co/storage/v1/object/public/item-photos/user-42/'),
      );
    });

    test('BarcodeLookupService valida EAN-13 e consulta nome do produto', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path.contains('7891000100103')) {
          return http.Response(
            jsonEncode({
              'product': {'product_name_pt': 'Leite Condensado Moça', 'brands': 'Nestlé'},
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final service = BarcodeLookupService(httpClient: mockHttp);
      expect(BarcodeLookupService.isValidCode('7891000100103'), isTrue);
      expect(BarcodeLookupService.isValidCode('123'), isFalse);

      final name = await service.lookupProductName('7891000100103');
      expect(name, 'Leite Condensado Moça (Nestlé)');
    });

    test(
      'ShoppingListRepositoryRemote enfileira toggle offline e sincroniza automaticamente ao reconectar',
      () async {
        final storage = InMemoryStorageService();
        var isOffline = false;
        var toggleRequestsSent = 0;

        final mockHttp = MockClient((request) async {
          if (request.url.path == '/api/v1/lists' && request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'lists': [
                  {
                    'id': 'list-off',
                    'title': 'Supermercado',
                    'category': 'Mercado',
                    'ownerName': 'Maicon',
                    'shareCode': 'LST-OFF123',
                    'isCompleted': false,
                    'items': [
                      {
                        'id': 'item-off-1',
                        'name': 'Arroz',
                        'quantity': 1,
                        'unit': 'kg',
                        'isPurchased': false,
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/history' && request.method == 'GET') {
            return http.Response(jsonEncode({'entries': []}), 200);
          }
          if (request.url.path == '/api/v1/lists/list-off/items/item-off-1/toggle') {
            if (isOffline) {
              throw http.ClientException('Sem conexão de rede');
            }
            toggleRequestsSent++;
            return http.Response(jsonEncode({'found': true, 'isPurchased': true}), 200);
          }
          return http.Response('not found', 404);
        });

        final apiClient = ListuaApiClient(
          baseUrl: 'https://api.listua.app',
          httpClient: mockHttp,
          tokenProvider: () => 'jwt-token',
        );

        final repo = ShoppingListRepositoryRemote(apiClient: apiClient, localStorage: storage);
        await repo.refresh();

        // Simula queda total de rede no mercado
        isOffline = true;
        final offRes = await repo.toggleItem(listId: 'list-off', itemId: 'item-off-1');
        expect(offRes, isA<Ok<void>>());
        expect(repo.lists.first.items.first.isPurchased, isTrue);
        expect(repo.pendingOfflineCount, 1);

        // Internet volta -> refresh() reenvia a fila offline automaticamente
        isOffline = false;
        await repo.refresh(includeHistory: false);
        expect(toggleRequestsSent, 1);
        expect(repo.pendingOfflineCount, 0);
      },
    );
  });
}
