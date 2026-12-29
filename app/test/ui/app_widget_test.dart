import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/config/dependencies.dart';
import 'package:listua_app/main.dart';

void main() {
  testWidgets('Listua inicia em Dark Theme Atlântico e navega entre Listas, Modo Mercado e Perfil',
      (tester) async {
    await tester.pumpWidget(ListuaApp(dependencies: AppDependencies.local()));
    await tester.pumpAndSettle();

    expect(find.text('Listua'), findsOneWidget);
    expect(find.text('Suas listas'), findsOneWidget);
    expect(find.text('Compras da Semana'), findsOneWidget);

    await tester.tap(find.text('Continuar compra'));
    await tester.pumpAndSettle();

    expect(find.text('MODO MERCADO'), findsOneWidget);
    expect(find.text('Abacate Hass'), findsOneWidget);

    await tester.tap(find.text('Abacate Hass'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Tema Escuro (Atlântico)'), findsOneWidget);
    expect(find.text('Privacidade & Legal (LGPD)'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
  });
}
