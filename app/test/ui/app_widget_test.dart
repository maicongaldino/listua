import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/config/dependencies.dart';
import 'package:listua_app/main.dart';

void main() {
  testWidgets('Fluxo completo: Login com Google → Listas → Modo Mercado → Perfil & LGPD',
      (tester) async {
    await tester.pumpWidget(ListuaApp(dependencies: AppDependencies.local()));
    await tester.pumpAndSettle();

    // Tela de Login Atlântico
    expect(find.text('Entrar no Listua'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Entrar com e-mail (código)'), findsOneWidget);

    // Login em 1 toque com Google
    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Maicon'), findsOneWidget);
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
    expect(find.text('Privacidade & Legal (LGPD)'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
  });
}
