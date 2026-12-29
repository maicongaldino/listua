import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/data/repositories/auth/auth_repository_local.dart';
import 'package:listua_app/data/repositories/preferences/preferences_repository.dart';
import 'package:listua_app/ui/home/view_models/home_viewmodel.dart';

import '../../../testing/fakes/fake_shopping_list_repository.dart';

void main() {
  group('HomeViewModel', () {
    test('deve separar listas ativas e planejadas e executar Command addSuggestion', () async {
      final authRepo = AuthRepositoryLocal();
      await authRepo.signInWithGoogle();
      final listRepo = FakeShoppingListRepository();
      final prefsRepo = PreferencesRepositoryLocal();
      final vm = HomeViewModel(
        authRepository: authRepo,
        shoppingListRepository: listRepo,
        preferencesRepository: prefsRepo,
      );

      expect(vm.userDisplayName, 'Maicon');
      expect(vm.activeLists, isNotEmpty);
      expect(vm.plannedLists, isNotEmpty);

      final before = vm.activeList.totalItems;
      await vm.addSuggestion.execute(vm.suggestions.first);

      expect(vm.addSuggestion.completed, isTrue);
      expect(vm.activeList.totalItems, before + 1);

      vm.dispose();
    });
  });
}
