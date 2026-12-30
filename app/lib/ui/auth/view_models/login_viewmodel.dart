import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/user_profile.dart';
import '../../../utils/command.dart';
import '../../../utils/password_policy.dart';
import '../../../utils/result.dart';

enum LoginStep { chooseMethod, signInPassword, signUp, verifySignupCode }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required AuthRepository authRepository}) : _authRepository = authRepository {
    signInGoogle = Command0<AuthUser>(_signInGoogle);
    signInApple = Command0<AuthUser>(_signInApple);
    signInPassword = Command1<AuthUser, ({String email, String password})>(_signInPassword);
    signUp = Command1<
      void,
      ({String displayName, String email, String password, String confirmPassword})
    >(_signUp);
    verifySignupCode = Command1<AuthUser, String>(_verifySignupCode);
    resendCode = Command0<void>(_resendCode);
    _authRepository.addListener(_onAuthChanged);
  }

  final AuthRepository _authRepository;

  late final Command0<AuthUser> signInGoogle;
  late final Command0<AuthUser> signInApple;
  late final Command1<AuthUser, ({String email, String password})> signInPassword;
  late final Command1<
    void,
    ({String displayName, String email, String password, String confirmPassword})
  >
  signUp;
  late final Command1<AuthUser, String> verifySignupCode;
  late final Command0<void> resendCode;

  LoginStep _step = LoginStep.chooseMethod;
  String _email = '';
  String _displayName = '';
  String? _errorMessage;
  String? _infoMessage;

  LoginStep get step => _step;
  String get email => _email;
  String get displayName => _displayName;
  String? get errorMessage => _errorMessage ?? _authRepository.lastAuthError;
  String? get infoMessage => _infoMessage;

  void _onAuthChanged() => notifyListeners();

  void goToStep(LoginStep next) {
    _errorMessage = null;
    _infoMessage = null;
    _step = next;
    notifyListeners();
  }

  Future<Result<AuthUser>> _signInGoogle() async {
    _errorMessage = null;
    _infoMessage = null;
    final res = await _authRepository.signInWithGoogle();
    if (res case Error(:final error)) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
    return res;
  }

  Future<Result<AuthUser>> _signInApple() async {
    _errorMessage = null;
    _infoMessage = null;
    final res = await _authRepository.signInWithApple();
    if (res case Error(:final error)) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
    return res;
  }

  Future<Result<AuthUser>> _signInPassword(({String email, String password}) creds) async {
    _errorMessage = null;
    _infoMessage = null;
    final normalized = creds.email.trim().toLowerCase();
    final res = await _authRepository.signInWithEmailPassword(
      email: normalized,
      password: creds.password,
    );
    if (res case Error(:final error)) {
      final msg = error.toString().replaceFirst('Exception: ', '');
      _errorMessage = msg;
      if (msg.toLowerCase().contains('não foi confirmado') ||
          msg.toLowerCase().contains('confirme seu e-mail')) {
        _email = normalized;
        _step = LoginStep.verifySignupCode;
      }
      notifyListeners();
    }
    return res;
  }

  Future<Result<void>> _signUp(
    ({String displayName, String email, String password, String confirmPassword}) data,
  ) async {
    _errorMessage = null;
    _infoMessage = null;
    final passwordError = PasswordPolicy.validate(data.password);
    if (passwordError != null) {
      _errorMessage = passwordError;
      notifyListeners();
      return Result.error(Exception(passwordError));
    }
    if (data.password != data.confirmPassword) {
      _errorMessage = 'As senhas não coincidem. Confira e tente novamente.';
      notifyListeners();
      return Result.error(Exception(_errorMessage));
    }
    final normalized = data.email.trim().toLowerCase();
    final trimmedName = data.displayName.trim();
    final res = await _authRepository.signUpWithEmailPassword(
      displayName: trimmedName,
      email: normalized,
      password: data.password,
    );
    switch (res) {
      case Ok():
        _email = normalized;
        _displayName = trimmedName;
        _step = LoginStep.verifySignupCode;
        notifyListeners();
      case Error(:final error):
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        notifyListeners();
    }
    return res;
  }

  Future<Result<AuthUser>> _verifySignupCode(String code) async {
    _errorMessage = null;
    _infoMessage = null;
    final res = await _authRepository.verifySignupCode(
      email: _email,
      code: code,
      displayName: _displayName,
    );
    if (res case Error(:final error)) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
    return res;
  }

  Future<Result<void>> _resendCode() async {
    _errorMessage = null;
    _infoMessage = null;
    final res = await _authRepository.resendSignupCode(_email);
    switch (res) {
      case Ok():
        _infoMessage = 'Novo código enviado para $_email.';
        notifyListeners();
      case Error(:final error):
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        notifyListeners();
    }
    return res;
  }

  @override
  void dispose() {
    _authRepository.removeListener(_onAuthChanged);
    signInGoogle.dispose();
    signInApple.dispose();
    signInPassword.dispose();
    signUp.dispose();
    verifySignupCode.dispose();
    resendCode.dispose();
    super.dispose();
  }
}
