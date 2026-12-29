import 'package:flutter/material.dart';
import '../../../data/repositories/preferences/preferences_repository.dart';
import '../../../domain/models/shopping_models.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required PreferencesRepository preferencesRepository})
      : _preferencesRepository = preferencesRepository {
    _preferencesRepository.addListener(notifyListeners);
  }

  final PreferencesRepository _preferencesRepository;

  UserPreferences get preferences => _preferencesRepository.preferences;
  bool get isDark => preferences.themeMode == ThemeMode.dark;

  void toggleDarkTheme(bool enabled) =>
      _preferencesRepository.setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);

  void toggleReducedMotion(bool enabled) =>
      _preferencesRepository.setReducedMotion(enabled);

  void toggleNotifications(bool enabled) =>
      _preferencesRepository.setNotificationsEnabled(enabled);

  @override
  void dispose() {
    _preferencesRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
