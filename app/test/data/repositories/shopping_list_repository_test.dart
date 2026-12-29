import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/data/repositories/shopping_list/shopping_list_repository_local.dart';
import 'package:listua_app/data/services/local_shopping_data_service.dart';
import 'package:listua_app/utils/result.dart';

void main() {
  group('ShoppingListRepositoryLocal', () {
    test('deve adicionar item e retornar Result.ok', () async {
      final repo = ShoppingListRepositoryLocal(service: const LocalShoppingDataService());
      final initialCount = repo.activeList.totalItems;

      final result = await repo.addItem(
        listId: repo.activeList.id,
        name: 'Água com gás',
        quantity: 6,
        unit: 'un',
        estimatedPrice: 2.50,
      );

      expect(result, isA<Ok>());
      expect(repo.activeList.totalItems, initialCount + 1);
      expect(repo.activeList.items.first.name, 'Água com gás');
    });

    test('deve retornar Result.error ao tentar adicionar item com nome vazio', () async {
      final repo = ShoppingListRepositoryLocal(service: const LocalShoppingDataService());

      final result = await repo.addItem(listId: repo.activeList.id, name: '   ');

      expect(result, isA<Error>());
    });

    test('deve duplicar lista do histórico resetando itens comprados', () async {
      final repo = ShoppingListRepositoryLocal(service: const LocalShoppingDataService());
      final entry = repo.history.first;

      final result = await repo.duplicateFromHistory(entry);

      expect(result, isA<Ok>());
      expect(repo.activeList.title, contains(entry.title));
      expect(repo.activeList.items.every((i) => !i.isPurchased), isTrue);
    });
  });
}
