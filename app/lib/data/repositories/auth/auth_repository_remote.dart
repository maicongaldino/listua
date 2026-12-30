import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/user_profile.dart';
import '../../../utils/password_policy.dart';
import '../../../utils/result.dart';
import '../../services/listua_api_client.dart';
import '../../services/local_storage_service.dart';
import 'auth_repository.dart';

/// Implementação remota de [AuthRepository] integrada ao Supabase Auth (GoTrue REST),
/// persistência de sessão PWA/Mobile e sincronização com o perfil LGPD na `Listua.API`.
class AuthRepositoryRemote extends AuthRepository {
  AuthRepositoryRemote({
    required String supabaseUrl,
    required String supabaseAnonKey,
    required ListuaApiClient apiClient,
    http.Client? httpClient,
    LocalStorageService? storage,
    Future<void> Function(Uri authorizeUri)? onLaunchOAuthUrl,
    this.oauthRedirectUrl,
    AuthUser? initialUser,
  }) : _supabaseUrl = supabaseUrl.endsWith('/')
           ? supabaseUrl.substring(0, supabaseUrl.length - 1)
           : supabaseUrl,
       _supabaseAnonKey = supabaseAnonKey,
       _api = apiClient,
       _http = httpClient ?? http.Client(),
       _storage = storage,
       _onLaunchOAuthUrl = onLaunchOAuthUrl,
       _currentUser = initialUser;

  static const _keyToken = 'listua_auth_token';
  static const _keyUser = 'listua_auth_user';

  final String _supabaseUrl;
  final String _supabaseAnonKey;
  final ListuaApiClient _api;
  final http.Client _http;
  final LocalStorageService? _storage;
  final Future<void> Function(Uri authorizeUri)? _onLaunchOAuthUrl;
  final String? oauthRedirectUrl;

  AuthUser? _currentUser;
  String? _accessToken;
  String? _verifiedSupabaseUserId;
  String? _lastAuthError;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  String? get lastAuthError => _lastAuthError;

  /// Registra erro amigável de retorno OAuth/Magic Link para exibição na tela de login.
  void setAuthError(String? message) {
    _lastAuthError = message;
    notifyListeners();
  }

  /// Token JWT retornado pelo Supabase Auth para autenticar chamadas à `Listua.API`.
  String? get accessToken => _accessToken;

  Map<String, String> get _supabaseHeaders => {
    'apikey': _supabaseAnonKey,
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Restaura sessão autenticada previamente salva no dispositivo / PWA.
  Future<void> restoreSession() async {
    final storage = _storage;
    if (storage == null) return;

    final savedToken = await storage.readString(_keyToken);
    final savedUserJson = await storage.readString(_keyUser);
    if (savedUserJson == null || savedUserJson.isEmpty) return;

    try {
      final map = jsonDecode(savedUserJson) as Map<String, dynamic>;
      final providerName = (map['provider'] as String?) ?? 'emailOtp';
      final provider = AuthProviderType.values.firstWhere(
        (v) => v.name == providerName,
        orElse: () => AuthProviderType.emailOtp,
      );

      _accessToken = savedToken;
      _currentUser = AuthUser(
        id: map['id'].toString(),
        displayName: (map['displayName'] as String?) ?? 'Usuário',
        provider: provider,
        email: map['email'] as String?,
        avatarUrl: map['avatarUrl'] as String?,
      );
      notifyListeners();
    } catch (_) {
      await _clearPersistedSession();
    }
  }

  /// Monta a URL oficial do Supabase Auth para iniciar OAuth (Google ou Apple).
  Uri buildOAuthAuthorizeUri(String provider, {String? redirectTo}) {
    final targetRedirect = redirectTo ?? oauthRedirectUrl;
    return Uri.parse('$_supabaseUrl/auth/v1/authorize').replace(
      queryParameters: {
        'provider': provider,
        if (targetRedirect != null && targetRedirect.isNotEmpty) 'redirect_to': targetRedirect,
      },
    );
  }

  /// Conclui o retorno OAuth ou Magic Link (fragmento `#access_token=...` do Supabase no PWA/Mobile).
  Future<Result<AuthUser>> completeOAuthCallback(
    Uri callbackUri, {
    AuthProviderType provider = AuthProviderType.google,
  }) async {
    final rawFragment = callbackUri.fragment.startsWith('/')
        ? callbackUri.fragment.substring(1)
        : callbackUri.fragment;
    final fragmentParams = rawFragment.isNotEmpty
        ? Uri.splitQueryString(rawFragment)
        : const <String, String>{};
    final callbackError =
        fragmentParams['error_description'] ??
        callbackUri.queryParameters['error_description'] ??
        fragmentParams['error'] ??
        callbackUri.queryParameters['error'];
    if (callbackError != null && callbackError.isNotEmpty) {
      final friendly = _friendlyCallbackError(callbackError);
      _lastAuthError = friendly;
      notifyListeners();
      return Result.error(Exception(friendly));
    }

    final token = fragmentParams['access_token'] ?? callbackUri.queryParameters['access_token'];
    if (token == null || token.isEmpty) {
      return Result.error(Exception('Token de autenticação ausente no retorno.'));
    }

    final callbackType = (fragmentParams['type'] ?? callbackUri.queryParameters['type'] ?? '')
        .toLowerCase();
    final resolvedProvider =
        (callbackType == 'magiclink' || callbackType == 'signup' || callbackType == 'email')
        ? AuthProviderType.emailOtp
        : provider;

    try {
      final userResp = await _http.get(
        Uri.parse('$_supabaseUrl/auth/v1/user'),
        headers: {..._supabaseHeaders, 'Authorization': 'Bearer $token'},
      );
      if (userResp.statusCode < 200 || userResp.statusCode >= 300) {
        _lastAuthError = 'Não foi possível validar sua sessão no Supabase. Tente entrar novamente.';
        notifyListeners();
        return Result.error(Exception(_lastAuthError));
      }

      final payload = jsonDecode(userResp.body) as Map<String, dynamic>;
      final meta = (payload['user_metadata'] as Map<String, dynamic>?) ?? const {};
      final email = payload['email'] as String?;
      final rawName =
          (meta['display_name'] as String?) ??
          (meta['full_name'] as String?) ??
          (meta['name'] as String?) ??
          (email?.split('@').first) ??
          'Usuário';
      final displayName = rawName.trim().split(RegExp(r'\s+')).first;
      final avatarUrl = meta['avatar_url'] as String?;
      final userId = payload['id']?.toString() ?? 'usr-oauth';

      _accessToken = token;
      _verifiedSupabaseUserId = userId;

      final sync = await _api.upsertMyProfile(
        displayName: displayName,
        email: email,
        authProvider: resolvedProvider.name,
        avatarUrl: avatarUrl,
        acceptedTermsVersion: '1.0',
      );
      if (sync case Error(:final error)) {
        _accessToken = null;
        _lastAuthError =
            'Login confirmado no e-mail, mas a API Listua não aceitou o token ainda. Tente novamente em instantes.';
        notifyListeners();
        return Result.error(error);
      }

      _lastAuthError = null;
      _currentUser = AuthUser(
        id: userId,
        displayName: displayName,
        email: email,
        avatarUrl: avatarUrl,
        provider: resolvedProvider,
      );
      await _persistSession();
      notifyListeners();
      return Result.ok(_currentUser!);
    } on Exception catch (e) {
      _lastAuthError = 'Falha ao concluir login: ${e.toString().replaceFirst('Exception: ', '')}';
      notifyListeners();
      return Result.error(e);
    }
  }

  @override
  Future<Result<AuthUser>> signInWithGoogle() => _launchOAuth('google');

  @override
  Future<Result<AuthUser>> signInWithApple() => _launchOAuth('apple');

  @override
  Future<Result<AuthUser>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    _lastAuthError = null;
    final normalized = email.trim().toLowerCase();
    if (!_isValidEmail(normalized)) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }
    if (password.length < 6) {
      return Result.error(Exception('A senha deve ter pelo menos 6 caracteres.'));
    }

    try {
      final response = await _http.post(
        Uri.parse('$_supabaseUrl/auth/v1/token?grant_type=password'),
        headers: _supabaseHeaders,
        body: jsonEncode({'email': normalized, 'password': password}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.error(Exception(_parseSupabaseError(response.body, response.statusCode)));
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final token = payload['access_token'] as String?;
      final userJson = (payload['user'] as Map<String, dynamic>?) ?? const {};
      if (token == null || token.isEmpty) {
        return Result.error(Exception('Token de autenticação ausente no retorno do login.'));
      }

      final meta = (userJson['user_metadata'] as Map<String, dynamic>?) ?? const {};
      final rawName =
          (meta['display_name'] as String?) ??
          (meta['full_name'] as String?) ??
          (meta['name'] as String?) ??
          normalized.split('@').first;
      final displayName = rawName.trim().isEmpty ? 'Usuário' : rawName.trim();
      final userId = userJson['id']?.toString() ?? 'usr-${normalized.hashCode.abs()}';

      _accessToken = token;
      _verifiedSupabaseUserId = userId;

      final sync = await _api.upsertMyProfile(
        displayName: displayName,
        email: normalized,
        authProvider: 'email_password',
        acceptedTermsVersion: '1.0',
      );
      if (sync case Error(:final error)) {
        _accessToken = null;
        return Result.error(error);
      }

      _currentUser = AuthUser(
        id: userId,
        displayName: displayName,
        email: normalized,
        provider: AuthProviderType.emailOtp,
      );
      await _persistSession();
      notifyListeners();
      return Result.ok(_currentUser!);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<void>> signUpWithEmailPassword({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _lastAuthError = null;
    final trimmedName = displayName.trim();
    if (trimmedName.length < 2) {
      return Result.error(Exception('Escolha um apelido com pelo menos 2 letras.'));
    }
    final normalized = email.trim().toLowerCase();
    if (!_isValidEmail(normalized)) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }
    final passwordError = PasswordPolicy.validate(password);
    if (passwordError != null) {
      return Result.error(Exception(passwordError));
    }

    try {
      final signupUri = Uri.parse('$_supabaseUrl/auth/v1/signup').replace(
        queryParameters: {
          if (oauthRedirectUrl != null && oauthRedirectUrl!.isNotEmpty)
            'redirect_to': oauthRedirectUrl!,
        },
      );
      final response = await _http.post(
        signupUri,
        headers: _supabaseHeaders,
        body: jsonEncode({
          'email': normalized,
          'password': password,
          'data': {'display_name': trimmedName},
        }),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.error(Exception(_parseSupabaseError(response.body, response.statusCode)));
      }

      final payload = jsonDecode(response.body);
      if (payload is Map<String, dynamic>) {
        final identities = payload['identities'];
        if (identities is List && identities.isEmpty) {
          return Result.error(
            Exception('Este e-mail já possui uma conta cadastrada. Faça login com sua senha.'),
          );
        }
      }
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<AuthUser>> verifySignupCode({
    required String email,
    required String code,
    required String displayName,
  }) async {
    _lastAuthError = null;
    final normalized = email.trim().toLowerCase();
    final digits = code.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6 || digits.length > 10) {
      return Result.error(Exception('Digite o código de confirmação enviado ao seu e-mail.'));
    }

    try {
      http.Response response = await _http.post(
        Uri.parse('$_supabaseUrl/auth/v1/verify'),
        headers: _supabaseHeaders,
        body: jsonEncode({'email': normalized, 'token': digits, 'type': 'signup'}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        response = await _http.post(
          Uri.parse('$_supabaseUrl/auth/v1/verify'),
          headers: _supabaseHeaders,
          body: jsonEncode({'email': normalized, 'token': digits, 'type': 'email'}),
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.error(Exception('Código inválido ou expirado.'));
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final token = payload['access_token'] as String?;
      final userJson = (payload['user'] as Map<String, dynamic>?) ?? const {};
      if (token == null || token.isEmpty) {
        return Result.error(Exception('Não foi possível ativar sua sessão após confirmar o código.'));
      }

      final trimmedName =
          displayName.trim().length >= 2 ? displayName.trim() : normalized.split('@').first;
      final userId = userJson['id']?.toString() ?? 'usr-${normalized.hashCode.abs()}';

      _accessToken = token;
      _verifiedSupabaseUserId = userId;

      final sync = await _api.upsertMyProfile(
        displayName: trimmedName,
        email: normalized,
        authProvider: 'email_password',
        acceptedTermsVersion: '1.0',
      );
      if (sync case Error(:final error)) {
        _accessToken = null;
        return Result.error(error);
      }

      _currentUser = AuthUser(
        id: userId,
        displayName: trimmedName,
        email: normalized,
        provider: AuthProviderType.emailOtp,
      );
      await _persistSession();
      notifyListeners();
      return Result.ok(_currentUser!);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<void>> resendSignupCode(String email) async {
    _lastAuthError = null;
    final normalized = email.trim().toLowerCase();
    if (!_isValidEmail(normalized)) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }

    try {
      final response = await _http.post(
        Uri.parse('$_supabaseUrl/auth/v1/resend'),
        headers: _supabaseHeaders,
        body: jsonEncode({'type': 'signup', 'email': normalized}),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const Result.ok(null);
      }
      return Result.error(Exception(_parseSupabaseError(response.body, response.statusCode)));
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  String _parseSupabaseError(String rawBody, int statusCode) {
    if (statusCode == 429) {
      return 'Aguarde alguns segundos antes de tentar novamente.';
    }
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        final code = (decoded['error_code'] ?? decoded['error'] ?? '').toString().toLowerCase();
        final msg = (decoded['msg'] ?? decoded['message'] ?? decoded['error_description'] ?? '')
            .toString()
            .toLowerCase();
        if (code.contains('invalid_credentials') || msg.contains('invalid login credentials')) {
          return 'E-mail ou senha incorretos.';
        }
        if (code.contains('email_not_confirmed') || msg.contains('email not confirmed')) {
          return 'Confirme seu e-mail com o código enviado antes de entrar.';
        }
        if (code.contains('user_already_exists') || msg.contains('already registered')) {
          return 'Este e-mail já está cadastrado. Faça login com sua senha.';
        }
        if (code.contains('weak_password') || msg.contains('password')) {
          return 'Escolha uma senha mais forte (mínimo 6 caracteres).';
        }
      }
    } catch (_) {}
    return 'Não foi possível concluir a autenticação (HTTP $statusCode).';
  }

  Future<Result<AuthUser>> _launchOAuth(String provider) async {
    _lastAuthError = null;
    final providerEnabled = await _isExternalProviderEnabled(provider);
    if (providerEnabled == false) {
      final label = provider == 'google' ? 'Google' : 'Apple';
      return Result.error(
        Exception(
          'Login com $label ainda não está ativado neste ambiente. Use "Entrar com e-mail" para acessar agora.',
        ),
      );
    }

    final uri = buildOAuthAuthorizeUri(provider);
    final launcher = _onLaunchOAuthUrl;
    if (launcher == null) {
      return Result.error(Exception('Redirecionamento OAuth ($provider) pronto em: $uri'));
    }
    await launcher(uri);
    return Result.error(Exception('Redirecionando para login seguro com $provider...'));
  }

  Future<bool?> _isExternalProviderEnabled(String provider) async {
    try {
      final resp = await _http.get(
        Uri.parse('$_supabaseUrl/auth/v1/settings'),
        headers: _supabaseHeaders,
      );
      if (resp.statusCode < 200 || resp.statusCode >= 300) return null;
      final payload = jsonDecode(resp.body);
      if (payload is Map<String, dynamic>) {
        final external = payload['external'];
        if (external is Map<String, dynamic> && external[provider] is bool) {
          return external[provider] as bool;
        }
      }
    } catch (_) {
      // Se /settings não responder ou estiver bloqueado, segue o fluxo padrão.
    }
    return null;
  }

  String _friendlyCallbackError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('expired') || lower.contains('otp_expired')) {
      return 'O link de acesso expirou ou já foi usado. Solicite um novo e-mail.';
    }
    if (lower.contains('not enabled') || lower.contains('unsupported provider')) {
      return 'Este provedor de login ainda não está ativado no Supabase. Use "Entrar com e-mail".';
    }
    return 'Não foi possível concluir o login ($raw).';
  }

  @override
  Future<Result<void>> requestEmailOtp(String email) async {
    _lastAuthError = null;
    final normalized = email.trim().toLowerCase();
    if (!_isValidEmail(normalized)) {
      return Result.error(Exception('Informe um e-mail válido.'));
    }

    try {
      final otpUri = Uri.parse('$_supabaseUrl/auth/v1/otp').replace(
        queryParameters: {
          if (oauthRedirectUrl != null && oauthRedirectUrl!.isNotEmpty)
            'redirect_to': oauthRedirectUrl!,
        },
      );
      final response = await _http.post(
        otpUri,
        headers: _supabaseHeaders,
        body: jsonEncode({'email': normalized, 'create_user': true}),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const Result.ok(null);
      }
      if (response.statusCode == 429) {
        return Result.error(
          Exception('Aguarde alguns segundos antes de solicitar outro e-mail de acesso.'),
        );
      }
      return Result.error(
        Exception('Falha ao enviar e-mail de acesso (HTTP ${response.statusCode}).'),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<bool>> verifyEmailOtp({required String email, required String code}) async {
    _lastAuthError = null;
    final normalized = email.trim().toLowerCase();
    final digits = code.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6 || digits.length > 10) {
      return Result.error(Exception('Digite o código de acesso enviado ao seu e-mail.'));
    }

    try {
      http.Response response = await _http.post(
        Uri.parse('$_supabaseUrl/auth/v1/verify'),
        headers: _supabaseHeaders,
        body: jsonEncode({'email': normalized, 'token': digits, 'type': 'email'}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        response = await _http.post(
          Uri.parse('$_supabaseUrl/auth/v1/verify'),
          headers: _supabaseHeaders,
          body: jsonEncode({'email': normalized, 'token': digits, 'type': 'magiclink'}),
        );
      }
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
    await _persistSession();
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
    await _persistSession();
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
    await _persistSession();
    notifyListeners();
    return Result.ok(_currentUser!);
  }

  @override
  Future<Result<void>> signOut() async {
    _currentUser = null;
    _accessToken = null;
    _verifiedSupabaseUserId = null;
    await _clearPersistedSession();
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

  Future<void> _persistSession() async {
    final storage = _storage;
    final user = _currentUser;
    if (storage == null || user == null) return;

    if (_accessToken != null && _accessToken!.isNotEmpty) {
      await storage.writeString(_keyToken, _accessToken!);
    }
    await storage.writeString(
      _keyUser,
      jsonEncode({
        'id': user.id,
        'displayName': user.displayName,
        'provider': user.provider.name,
        'email': user.email,
        'avatarUrl': user.avatarUrl,
      }),
    );
  }

  Future<void> _clearPersistedSession() async {
    final storage = _storage;
    if (storage == null) return;
    await storage.remove(_keyToken);
    await storage.remove(_keyUser);
  }

  bool _isValidEmail(String value) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
}
