import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:listua_app/config/dependencies.dart';
import 'package:listua_app/data/services/local_storage_service.dart';
import 'package:listua_app/main.dart';

/// Teste E2E oficial do Listua (`integration_test`).
///
/// Como executar:
/// - Mobile/Desktop: `flutter test integration_test/app_e2e_test.dart`
/// - Web (Chrome): `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_e2e_test.dart -d chrome`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Jornada E2E completa: Login → Listas → Modo Mercado → Histórico → Perfil & LGPD', (
    tester,
  ) async {
    final storage = InMemoryStorageService();
    final deps = AppDependencies.local(storage: storage);

    await tester.pumpWidget(ListuaApp(dependencies: deps));
    await tester.pumpAndSettle();

    // 1. Login com Google (1 toque)
    expect(find.text('Entrar no Listua'), findsOneWidget);
    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();

    // 2. Tela inicial — Suas listas
    expect(find.text('Olá, Maicon'), findsOneWidget);
    expect(find.text('Compras da Semana'), findsOneWidget);

    // 3. Abrir Modo Mercado e marcar item com uma mão
    await tester.tap(find.text('Continuar compra'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('MODO MERCADO'), findsOneWidget);

    await tester.tap(find.text('Abacate Hass'));
    await tester.pump(const Duration(milliseconds: 350));

    // 4. Navegar para Histórico e duplicar lista anterior
    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('Duplicar lista'), findsWidgets);

    // 5. Navegar para Perfil, alternar tema Atlântico e testar fluxo de exclusão LGPD
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Tema Escuro (Atlântico)'), findsOneWidget);
    expect(find.text('Privacidade & Legal (LGPD)'), findsOneWidget);

    // Alternar para tema claro cinza suave
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    // Abrir confirmação de exclusão LGPD e confirmar exclusão
    await tester.scrollUntilVisible(find.text('Direitos LGPD & Excluir conta'), 200);
    await tester.tap(find.text('Direitos LGPD & Excluir conta'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir conta (LGPD)'), findsOneWidget);
    await tester.tap(find.text('Excluir minha conta'));
    await tester.pumpAndSettle();

    // Deve retornar imediatamente para a tela de login após exclusão da conta
    expect(find.text('Entrar no Listua'), findsOneWidget);
  });
}
