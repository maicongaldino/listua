import 'package:flutter/material.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../domain/models/shopping_models.dart';
import '../../../domain/models/user_profile.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class UpdateProfilePayload {
  const UpdateProfilePayload({required this.displayName, this.avatarUrl, this.clearAvatar = false});

  final String displayName;
  final String? avatarUrl;
  final bool clearAvatar;
}

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required AuthRepository authRepository,
    required PreferencesRepository preferencesRepository,
  }) : _authRepository = authRepository,
       _preferencesRepository = preferencesRepository {
    updateProfile = Command1<AuthUser, UpdateProfilePayload>(_updateProfile);
    signOut = Command0<void>(_authRepository.signOut);
    deleteAccount = Command0<void>(_authRepository.deleteAccount);
    _authRepository.addListener(notifyListeners);
    _preferencesRepository.addListener(notifyListeners);
  }

  final AuthRepository _authRepository;
  final PreferencesRepository _preferencesRepository;

  late final Command1<AuthUser, UpdateProfilePayload> updateProfile;
  late final Command0<void> signOut;
  late final Command0<void> deleteAccount;

  AuthUser? get user => _authRepository.currentUser;
  UserPreferences get preferences => _preferencesRepository.preferences;
  bool get isDark => preferences.themeMode == ThemeMode.dark;

  void toggleDarkTheme(bool enabled) =>
      _preferencesRepository.setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);

  void toggleReducedMotion(bool enabled) => _preferencesRepository.setReducedMotion(enabled);

  void toggleNotifications(bool enabled) => _preferencesRepository.setNotificationsEnabled(enabled);

  void toggleLargeText(bool enabled) => _preferencesRepository.setLargeText(enabled);

  Future<Result<AuthUser>> _updateProfile(UpdateProfilePayload payload) {
    return _authRepository.updateProfile(
      displayName: payload.displayName,
      avatarUrl: payload.avatarUrl,
      clearAvatar: payload.clearAvatar,
    );
  }

  @override
  void dispose() {
    _authRepository.removeListener(notifyListeners);
    _preferencesRepository.removeListener(notifyListeners);
    updateProfile.dispose();
    signOut.dispose();
    deleteAccount.dispose();
    super.dispose();
  }
}
