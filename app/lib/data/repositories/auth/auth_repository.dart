import 'package:flutter/foundation.dart';

import '../../../domain/models/user_profile.dart';
import '../../../utils/result.dart';

/// Contrato abstrato de autenticação (Single Source of Truth — substituível por Supabase Auth na LISTUA-0005).
abstract class AuthRepository extends ChangeNotifier {
  AuthUser? get currentUser;
  bool get isAuthenticated => currentUser != null;
  String? get lastAuthError => null;

  Future<Result<AuthUser>> signInWithGoogle();
  Future<Result<AuthUser>> signInWithApple();
  Future<Result<AuthUser>> signInWithEmailPassword({
    required String email,
    required String password,
  });
  Future<Result<void>> signUpWithEmailPassword({
    required String displayName,
    required String email,
    required String password,
  });
  Future<Result<AuthUser>> verifySignupCode({
    required String email,
    required String code,
    required String displayName,
  });
  Future<Result<void>> resendSignupCode(String email);
  Future<Result<void>> requestEmailOtp(String email);
  Future<Result<bool>> verifyEmailOtp({required String email, required String code});
  Future<Result<AuthUser>> completeEmailProfile({
    required String email,
    required String displayName,
  });
  Future<Result<AuthUser>> continueAsGuest(String displayName);
  Future<Result<AuthUser>> updateProfile({
    required String displayName,
    String? avatarUrl,
    bool clearAvatar = false,
  });
  Future<Result<void>> signOut();
  Future<Result<void>> deleteAccount();
}
