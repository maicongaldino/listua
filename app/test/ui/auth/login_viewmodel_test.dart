import 'package:flutter_test/flutter_test.dart';
import 'package:listua_app/data/repositories/auth/auth_repository_local.dart';
import 'package:listua_app/ui/auth/view_models/login_viewmodel.dart';

void main() {
  group('LoginViewModel', () {
    test('deve autenticar em 1 toque via Google', () async {
      final authRepo = AuthRepositoryLocal();
      final vm = LoginViewModel(authRepository: authRepo);

      await vm.signInGoogle.execute();

      expect(authRepo.isAuthenticated, isTrue);
      expect(authRepo.currentUser?.displayName, 'Maicon');
      vm.dispose();
    });

    test('deve autenticar com e-mail e senha', () async {
      final authRepo = AuthRepositoryLocal();
      final vm = LoginViewModel(authRepository: authRepo);

      await vm.signInPassword.execute((email: 'ana@exemplo.com', password: '123'));
      expect(authRepo.isAuthenticated, isFalse);
      expect(vm.errorMessage, isNotNull);

      await vm.signInPassword.execute((email: 'ana@exemplo.com', password: 'segredo123'));
      expect(authRepo.isAuthenticated, isTrue);
      expect(authRepo.currentUser?.email, 'ana@exemplo.com');

      vm.dispose();
    });

    test('deve exigir senha forte e confirmação igual antes de criar conta', () async {
      final authRepo = AuthRepositoryLocal();
      final vm = LoginViewModel(authRepository: authRepo);

      // Senha fraca deve ser bloqueada
      await vm.signUp.execute((
        displayName: 'Ana',
        email: 'ana@exemplo.com',
        password: 'segredo123',
        confirmPassword: 'segredo123',
      ));
      expect(vm.step, LoginStep.chooseMethod);
      expect(vm.errorMessage, isNotNull);

      // Confirmação divergente deve ser bloqueada
      await vm.signUp.execute((
        displayName: 'Ana',
        email: 'ana@exemplo.com',
        password: 'Listua@2026',
        confirmPassword: 'Listua@2027',
      ));
      expect(vm.errorMessage, contains('não coincidem'));

      // Senha forte + confirmação igual avança para código de confirmação
      await vm.signUp.execute((
        displayName: 'Ana',
        email: 'ana@exemplo.com',
        password: 'Listua@2026',
        confirmPassword: 'Listua@2026',
      ));
      expect(vm.step, LoginStep.verifySignupCode);

      // Código inválido deve manter no passo verifySignupCode com erro
      await vm.verifySignupCode.execute('123');
      expect(vm.step, LoginStep.verifySignupCode);
      expect(vm.errorMessage, isNotNull);

      // Código válido de 8 dígitos ativa a conta e autentica
      await vm.verifySignupCode.execute('16052170');
      expect(authRepo.isAuthenticated, isTrue);
      expect(authRepo.currentUser?.displayName, 'Ana');
      expect(authRepo.currentUser?.email, 'ana@exemplo.com');

      vm.dispose();
    });
  });
}
