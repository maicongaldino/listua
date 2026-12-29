import 'package:flutter/material.dart';
import '../../../domain/models/shopping_models.dart';

/// Contrato abstrato de preferências (tema, movimento reduzido e notificações).
abstract class PreferencesRepository extends ChangeNotifier {
  UserPreferences get preferences;

  void setThemeMode(ThemeMode mode);
  void setReducedMotion(bool value);
  void setNotificationsEnabled(bool value);
}

class PreferencesRepositoryLocal extends PreferencesRepository {
  UserPreferences _preferences = const UserPreferences();

  @override
  UserPreferences get preferences => _preferences;

  @override
  void setThemeMode(ThemeMode mode) {
    _preferences = _preferences.copyWith(themeMode: mode);
    notifyListeners();
  }

  @override
  void setReducedMotion(bool value) {
    _preferences = _preferences.copyWith(reducedMotion: value);
    notifyListeners();
  }

  @override
  void setNotificationsEnabled(bool value) {
    _preferences = _preferences.copyWith(notificationsEnabled: value);
    notifyListeners();
  }
}
