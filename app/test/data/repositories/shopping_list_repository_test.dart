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

    test('deve criar nova lista, editar item e finalizar compra no histórico', () async {
      final repo = ShoppingListRepositoryLocal(service: const LocalShoppingDataService());
      final initialHistoryLen = repo.history.length;

      final createResult = await repo.createList(
        title: 'Feira de Sábado',
        category: 'Mercado',
        budget: 180,
      );
      expect(createResult, isA<Ok>());
      expect(repo.activeList.title, 'Feira de Sábado');

      final addResult = await repo.addItem(
        listId: repo.activeList.id,
        name: 'Tomate',
        quantity: 1,
        unit: 'kg',
        estimatedPrice: 8.5,
      );
      expect(addResult, isA<Ok>());
      final addedItem = repo.activeList.items.first;

      final updateResult = await repo.updateItem(
        listId: repo.activeList.id,
        itemId: addedItem.id,
        name: 'Tomate italiano',
        quantity: 2,
        unit: 'kg',
        notes: 'Maduros',
        estimatedPrice: 9.0,
      );
      expect(updateResult, isA<Ok>());
      expect(repo.activeList.items.first.name, 'Tomate italiano');
      expect(repo.activeList.items.first.quantity, 2);

      await repo.toggleItem(listId: repo.activeList.id, itemId: addedItem.id);
      final completeResult = await repo.completeList(repo.activeList.id);
      expect(completeResult, isA<Ok>());
      expect(repo.history.length, initialHistoryLen + 1);
      expect(repo.history.first.title, 'Feira de Sábado');
      expect(repo.history.first.totalSpent, 18.0);
    });
  });
}
