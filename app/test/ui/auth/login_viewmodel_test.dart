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

    test('deve completar fluxo completo de E-mail + código OTP 6 dígitos + apelido', () async {
      final authRepo = AuthRepositoryLocal();
      final vm = LoginViewModel(authRepository: authRepo);

      await vm.requestOtp.execute('ana@exemplo.com');
      expect(vm.step, LoginStep.verifyOtp);

      // Código inválido deve manter no passo verifyOtp com erro
      await vm.verifyOtp.execute('123');
      expect(vm.step, LoginStep.verifyOtp);
      expect(vm.errorMessage, isNotNull);

      // Código válido de 6 dígitos avança para apelido
      await vm.verifyOtp.execute('482910');
      expect(vm.step, LoginStep.completeNickname);

      await vm.completeNickname.execute('Ana');
      expect(authRepo.isAuthenticated, isTrue);
      expect(authRepo.currentUser?.displayName, 'Ana');
      expect(authRepo.currentUser?.email, 'ana@exemplo.com');

      vm.dispose();
    });
  });
}
