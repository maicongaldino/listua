import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../domain/models/user_profile.dart';
import '../../../utils/result.dart';
import '../../services/listua_api_client.dart';
import 'auth_repository.dart';

/// Implementação remota de [AuthRepository] integrada ao Supabase Auth (GoTrue REST)
/// e sincronizada com o perfil mínimo LGPD na `Listua.API` (`PUT /api/v1/users/me`).
class AuthRepositoryRemote extends AuthRepository {
  AuthRepositoryRemote({
    required String supabaseUrl,
    required String supabaseAnonKey,
    required ListuaApiClient apiClient,
    http.Client? httpClient,
    AuthUser? initialUser,
  })  : _supabaseUrl = supabaseUrl.endsWith('/')
            ? supabaseUrl.substring(0, supabaseUrl.length - 1)
            : supabaseUrl,
        _supabaseAnonKey = supabaseAnonKey,
        _api = apiClient,
        _http = httpClient ?? http.Client(),
        _currentUser = initialUser;

  final String _supabaseUrl;
  final String _supabaseAnonKey;
  final ListuaApiClient _api;
  final http.Client _http;

  AuthUser? _currentUser;
  String? _accessToken;
  String? _verifiedSupabaseUserId;

  @override
  AuthUser? get currentUser => _currentUser;

  /// Token JWT retornado pelo Supabase Auth para autenticar chamadas à `Listua.API`.
  String? get accessToken => _accessToken;

  Map<String, String> get _supabaseHeaders => {
        'apikey': _supabaseAnonKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  @override
  Future<Result<AuthUser>> signInWithGoogle() async {
    return Result.error(
      Exception(
        'OAuth Google nativo requer redirecionamento no dispositivo com SUPABASE_URL configurado.',
      ),
    );
  }

  @override
  Future<Result<AuthUser>> signInWithApple() async {
    return Result.error(
      Exception(
        'Sign in with Apple requer build iOS/macOS configurado no Supabase Auth.',
      ),
    );
  }

  @override
  Future<Result<void>> requestEmailOtp(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!_isValidEmail(normalized)) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }

    try {
      final response = await _http.post(
        Uri.parse('$_supabaseUrl/auth/v1/otp'),
        headers: _supabaseHeaders,
        body: jsonEncode({
          'email': normalized,
          'create_user': true,
        }),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const Result.ok(null);
      }
      return Result.error(
        Exception('Falha ao enviar código OTP (HTTP ${response.statusCode}).'),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<bool>> verifyEmailOtp({
    required String email,
    required String code,
  }) async {
    final normalized = email.trim().toLowerCase();
    final digits = code.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 6) {
      return Result.error(Exception('Digite o código de 6 dígitos enviado ao seu e-mail.'));
    }

    try {
      final response = await _http.post(
        Uri.parse('$_supabaseUrl/auth/v1/verify'),
        headers: _supabaseHeaders,
        body: jsonEncode({
          'email': normalized,
          'token': digits,
          'type': 'email',
        }),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.error(Exception('Código inválido ou expirado.'));
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      _accessToken = payload['access_token'] as String?;
      final userJson = payload['user'] as Map<String, dynamic>?;
      _verifiedSupabaseUserId = userJson?['id']?.toString();
      return const Result.ok(true);
    } on Exception catch (e) {
      return Result.error(e);
    }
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

    final normalized = email.trim().toLowerCase();
    final syncResult = await _api.upsertMyProfile(
      displayName: trimmed,
      email: normalized,
      authProvider: 'email_otp',
      acceptedTermsVersion: '1.0',
    );
    if (syncResult case Error(:final error)) {
      return Result.error(error);
    }

    _currentUser = AuthUser(
      id: _verifiedSupabaseUserId ?? 'usr-${normalized.hashCode.abs()}',
      displayName: trimmed,
      email: normalized,
      provider: AuthProviderType.emailOtp,
    );
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<AuthUser>> continueAsGuest(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      return Result.error(Exception('Informe como devemos chamar você na lista.'));
    }
    _currentUser = AuthUser(
      id: 'guest-${DateTime.now().millisecondsSinceEpoch}',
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
    final user = _currentUser;
    if (user == null) {
      return Result.error(Exception('Nenhum usuário autenticado.'));
    }
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      return Result.error(Exception('O apelido precisa ter pelo menos 2 letras.'));
    }

    if (user.provider != AuthProviderType.guest) {
      final sync = await _api.upsertMyProfile(
        displayName: trimmed,
        email: user.email,
        authProvider: user.provider.name,
        avatarUrl: clearAvatar ? null : (avatarUrl ?? user.avatarUrl),
      );
      if (sync case Error(:final error)) {
        return Result.error(error);
      }
    }

    _currentUser = user.copyWith(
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
    _accessToken = null;
    _verifiedSupabaseUserId = null;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    final user = _currentUser;
    if (user != null && user.provider != AuthProviderType.guest) {
      final res = await _api.deleteMyProfile();
      if (res case Error(:final error)) {
        return Result.error(error);
      }
    }
    return signOut();
  }

  bool _isValidEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
}
