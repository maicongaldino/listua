import '../../../domain/models/user_profile.dart';
import '../../../utils/password_policy.dart';
import '../../../utils/result.dart';
import 'auth_repository.dart';

/// Implementação local do AuthRepository para desenvolvimento e testes sem dependências externas.
class AuthRepositoryLocal extends AuthRepository {
  AuthRepositoryLocal({AuthUser? initialUser}) : _currentUser = initialUser;

  AuthUser? _currentUser;
  String? _pendingEmail;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<Result<AuthUser>> signInWithGoogle() async {
    _currentUser = const AuthUser(
      id: 'local-google-01',
      displayName: 'Maicon',
      email: 'maicon@listua.app',
      provider: AuthProviderType.google,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<AuthUser>> signInWithApple() async {
    _currentUser = const AuthUser(
      id: 'local-apple-01',
      displayName: 'Maicon',
      email: 'maicon@privaterelay.appleid.com',
      provider: AuthProviderType.apple,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<AuthUser>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }
    if (password.length < 6) {
      return Result.error(Exception('A senha deve ter pelo menos 6 caracteres.'));
    }
    _currentUser = AuthUser(
      id: 'local-email-${normalized.hashCode.abs()}',
      displayName: normalized.split('@').first,
      email: normalized,
      provider: AuthProviderType.emailOtp,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<void>> signUpWithEmailPassword({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      return Result.error(Exception('Escolha um apelido com pelo menos 2 letras.'));
    }
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }
    final passwordError = PasswordPolicy.validate(password);
    if (passwordError != null) {
      return Result.error(Exception(passwordError));
    }
    _pendingEmail = normalized;
    return const Result.ok(null);
  }

  @override
  Future<Result<AuthUser>> verifySignupCode({
    required String email,
    required String code,
    required String displayName,
  }) async {
    final digits = code.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6 || digits.length > 10) {
      return Result.error(Exception('Digite o código de confirmação enviado ao seu e-mail.'));
    }
    final normalized = email.trim().toLowerCase();
    final trimmed = displayName.trim().isEmpty ? normalized.split('@').first : displayName.trim();
    _currentUser = AuthUser(
      id: 'local-signup-${DateTime.now().microsecondsSinceEpoch}',
      displayName: trimmed,
      email: normalized,
      provider: AuthProviderType.emailOtp,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<void>> resendSignupCode(String email) => requestEmailOtp(email);

  @override
  Future<Result<void>> requestEmailOtp(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }
    _pendingEmail = normalized;
    return const Result.ok(null);
  }

  @override
  Future<Result<bool>> verifyEmailOtp({required String email, required String code}) async {
    final trimmed = code.trim();
    if (_pendingEmail != email.trim().toLowerCase()) {
      return Result.error(Exception('Solicite um código para este e-mail primeiro.'));
    }
    if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
      return Result.error(Exception('Digite os 6 números do código enviado ao seu e-mail.'));
    }
    // Retorna true indicando primeiro acesso (precisa escolher apenas o apelido)
    return const Result.ok(true);
  }

  @override
  Future<Result<AuthUser>> completeEmailProfile({
    required String email,
    required String displayName,
  }) async {
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      return Result.error(Exception('Escolha um apelido com pelo menos 2 letras.'));
    }
    _currentUser = AuthUser(
      id: 'local-otp-${DateTime.now().microsecondsSinceEpoch}',
      displayName: trimmed,
      email: email.trim().toLowerCase(),
      provider: AuthProviderType.emailOtp,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<AuthUser>> continueAsGuest(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      return Result.error(Exception('Informe como devemos te chamar na lista.'));
    }
    _currentUser = AuthUser(
      id: 'local-guest-${DateTime.now().microsecondsSinceEpoch}',
      displayName: trimmed,
      provider: AuthProviderType.guest,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<AuthUser>> updateProfile({
    required String displayName,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    if (_currentUser == null) {
      return Result.error(Exception('Usuário não autenticado.'));
    }
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      return Result.error(Exception('O apelido deve ter pelo menos 2 caracteres.'));
    }
    _currentUser = _currentUser!.copyWith(
      displayName: trimmed,
      avatarUrl: avatarUrl,
      clearAvatar: clearAvatar,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<void>> signOut() async {
    _currentUser = null;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    _currentUser = null;
    notifyListeners();
    return const Result.ok(null);
  }
}
