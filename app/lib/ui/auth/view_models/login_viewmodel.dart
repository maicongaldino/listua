import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/user_profile.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

enum LoginStep { chooseMethod, enterEmail, verifyOtp, completeNickname }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required AuthRepository authRepository}) : _authRepository = authRepository {
    signInGoogle = Command0<AuthUser>(_signInGoogle);
    signInApple = Command0<AuthUser>(_signInApple);
    requestOtp = Command1<void, String>(_requestOtp);
    verifyOtp = Command1<bool, String>(_verifyOtp);
    completeNickname = Command1<AuthUser, String>(_completeNickname);
    _authRepository.addListener(_onAuthChanged);
  }

  final AuthRepository _authRepository;

  late final Command0<AuthUser> signInGoogle;
  late final Command0<AuthUser> signInApple;
  late final Command1<void, String> requestOtp;
  late final Command1<bool, String> verifyOtp;
  late final Command1<AuthUser, String> completeNickname;

  LoginStep _step = LoginStep.chooseMethod;
  String _email = '';
  String? _errorMessage;

  LoginStep get step => _step;
  String get email => _email;
  String? get errorMessage => _errorMessage ?? _authRepository.lastAuthError;

  void _onAuthChanged() => notifyListeners();

  void goToStep(LoginStep next) {
    _errorMessage = null;
    _step = next;
    notifyListeners();
  }

  Future<Result<AuthUser>> _signInGoogle() async {
    _errorMessage = null;
    final res = await _authRepository.signInWithGoogle();
    if (res case Error(:final error)) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
    return res;
  }

  Future<Result<AuthUser>> _signInApple() async {
    _errorMessage = null;
    final res = await _authRepository.signInWithApple();
    if (res case Error(:final error)) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
    return res;
  }

  Future<Result<void>> _requestOtp(String rawEmail) async {
    _errorMessage = null;
    final res = await _authRepository.requestEmailOtp(rawEmail);
    switch (res) {
      case Ok():
        _email = rawEmail.trim().toLowerCase();
        _step = LoginStep.verifyOtp;
        notifyListeners();
      case Error(:final error):
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        notifyListeners();
    }
    return res;
  }

  Future<Result<bool>> _verifyOtp(String code) async {
    _errorMessage = null;
    final res = await _authRepository.verifyEmailOtp(email: _email, code: code);
    switch (res) {
      case Ok():
        _step = LoginStep.completeNickname;
        notifyListeners();
      case Error(:final error):
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        notifyListeners();
    }
    return res;
  }

  Future<Result<AuthUser>> _completeNickname(String nickname) async {
    _errorMessage = null;
    final res = await _authRepository.completeEmailProfile(email: _email, displayName: nickname);
    if (res is Error<AuthUser>) {
      _errorMessage = res.error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
    return res;
  }

  @override
  void dispose() {
    _authRepository.removeListener(_onAuthChanged);
    signInGoogle.dispose();
    signInApple.dispose();
    requestOtp.dispose();
    verifyOtp.dispose();
    completeNickname.dispose();
    super.dispose();
  }
}
