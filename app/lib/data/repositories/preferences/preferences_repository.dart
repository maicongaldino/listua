import 'package:flutter/material.dart';

import '../../../domain/models/shopping_models.dart';
import '../../services/local_storage_service.dart';

/// Contrato abstrato de preferências (tema, movimento reduzido e notificações).
abstract class PreferencesRepository extends ChangeNotifier {
  UserPreferences get preferences;

  Future<void> hydrate();
  void setThemeMode(ThemeMode mode);
  void setReducedMotion(bool value);
  void setNotificationsEnabled(bool value);
  void setLargeText(bool value);
}

class PreferencesRepositoryLocal extends PreferencesRepository {
  PreferencesRepositoryLocal({LocalStorageService? storage}) : _storage = storage;

  static const _keyTheme = 'listua_pref_theme';
  static const _keyReducedMotion = 'listua_pref_reduced_motion';
  static const _keyNotifications = 'listua_pref_notifications';
  static const _keyLargeText = 'listua_pref_large_text';

  final LocalStorageService? _storage;
  UserPreferences _preferences = const UserPreferences();

  @override
  UserPreferences get preferences => _preferences;

  @override
  Future<void> hydrate() async {
    final storage = _storage;
    if (storage == null) return;

    final savedTheme = await storage.readString(_keyTheme);
    final savedReduced = await storage.readBool(_keyReducedMotion);
    final savedNotif = await storage.readBool(_keyNotifications);
    final savedLargeText = await storage.readBool(_keyLargeText);

    _preferences = _preferences.copyWith(
      themeMode: savedTheme == 'light'
          ? ThemeMode.light
          : (savedTheme == 'dark' ? ThemeMode.dark : _preferences.themeMode),
      reducedMotion: savedReduced ?? _preferences.reducedMotion,
      notificationsEnabled: savedNotif ?? _preferences.notificationsEnabled,
      largeText: savedLargeText ?? _preferences.largeText,
    );
    notifyListeners();
  }

  @override
  void setThemeMode(ThemeMode mode) {
    _preferences = _preferences.copyWith(themeMode: mode);
    _storage?.writeString(_keyTheme, mode == ThemeMode.light ? 'light' : 'dark');
    notifyListeners();
  }

  @override
  void setReducedMotion(bool value) {
    _preferences = _preferences.copyWith(reducedMotion: value);
    _storage?.writeBool(_keyReducedMotion, value);
    notifyListeners();
  }

  @override
  void setNotificationsEnabled(bool value) {
    _preferences = _preferences.copyWith(notificationsEnabled: value);
    _storage?.writeBool(_keyNotifications, value);
    notifyListeners();
  }

  @override
  void setLargeText(bool value) {
    _preferences = _preferences.copyWith(largeText: value);
    _storage?.writeBool(_keyLargeText, value);
    notifyListeners();
  }
}
