import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/config/dependencies.dart';
import 'package:listua_app/domain/models/user_profile.dart';
import 'package:listua_app/main.dart';
import 'package:listua_app/ui/core/ui/atlantic_glass_bars.dart';

void main() {
  testWidgets('Fluxo completo Mobile: Login com Google → Listas → Modo Mercado → Perfil & LGPD', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(ListuaApp(dependencies: AppDependencies.local()));
    await tester.pumpAndSettle();

    // Tela de Login Atlântico
    expect(find.text('Entrar no Listua'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Entrar com e-mail e senha'), findsOneWidget);
    expect(find.text('Não tem conta? Criar conta'), findsOneWidget);

    // Login em 1 toque com Google
    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();

    expect(find.byType(AtlanticAppleNavBar), findsOneWidget);
    expect(find.byType(AtlanticGlassSideRail), findsNothing);
    expect(find.textContaining(', Maicon'), findsOneWidget);
    expect(find.text('Suas listas'), findsOneWidget);

    // Modo Mercado (com LivePulseDot contínuo)
    await tester.tap(find.text('Continuar compra'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('MODO MERCADO'), findsOneWidget);

    await tester.tap(find.text('Abacate Hass'));
    await tester.pump(const Duration(milliseconds: 350));

    // Perfil & LGPD
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Tema Escuro (Atlântico)'), findsOneWidget);
    expect(find.text('Letras maiores (leitura confortável)'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Privacidade & Legal (LGPD)'), 200);
    expect(find.text('Privacidade & Legal (LGPD)'), findsOneWidget);
  });

  testWidgets(
    'Layout Desktop Web (1280x800) exibe barra lateral translúcida em vez do dock mobile',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const user = AuthUser(
        id: 'usr-desktop',
        displayName: 'Maicon',
        provider: AuthProviderType.google,
        email: 'maicon@listua.app',
      );

      await tester.pumpWidget(ListuaApp(dependencies: AppDependencies.local(initialUser: user)));
      await tester.pumpAndSettle();

      expect(find.byType(AtlanticCompactHeader), findsOneWidget);
      expect(find.byType(AtlanticGlassSideRail), findsOneWidget);
      expect(find.byType(AtlanticAppleNavBar), findsNothing);
      expect(find.text('NAVEGAÇÃO'), findsOneWidget);

      // Navega para Histórico pela barra lateral
      await tester.tap(find.text('Histórico'));
      await tester.pumpAndSettle();
      expect(find.text('Duplicar lista'), findsWidgets);
    },
  );
}
