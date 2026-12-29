import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/main.dart';

void main() {
  testWidgets('Listua inicia em Dark Theme Atlântico e permite alternar para Modo Mercado e Tema Claro',
      (tester) async {
    await tester.pumpWidget(const ListuaApp());
    await tester.pumpAndSettle();

    expect(find.text('Listua'), findsOneWidget);
    expect(find.text('Suas listas'), findsOneWidget);
    expect(find.text('Compras da Semana'), findsOneWidget);

    // Entrar no Modo Mercado pelo botão principal
    await tester.tap(find.text('Continuar compra'));
    await tester.pumpAndSettle();

    expect(find.text('MODO MERCADO'), findsOneWidget);
    expect(find.text('Abacate Hass'), findsOneWidget);

    // Marcar item no Modo Mercado
    await tester.tap(find.text('Abacate Hass'));
    await tester.pumpAndSettle();

    // Ir para Perfil e alternar Tema Claro/Escuro
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Tema Escuro (Atlântico)'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
  });
}
