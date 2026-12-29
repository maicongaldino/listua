import 'package:shared_preferences/shared_preferences.dart';

/// Abstração de armazenamento local chave-valor (Web localStorage / Android / iOS).
abstract class LocalStorageService {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<bool?> readBool(String key);
  Future<void> writeBool(String key, bool value);
  Future<void> remove(String key);
}

/// Implementação real via `shared_preferences` (funciona em PWA Web, iOS e Android).
class SharedPreferencesStorageService implements LocalStorageService {
  SharedPreferencesStorageService();

  SharedPreferences? _instance;

  Future<SharedPreferences> _prefs() async =>
      _instance ??= await SharedPreferences.getInstance();

  @override
  Future<String?> readString(String key) async => (await _prefs()).getString(key);

  @override
  Future<void> writeString(String key, String value) async =>
      (await _prefs()).setString(key, value);

  @override
  Future<bool?> readBool(String key) async => (await _prefs()).getBool(key);

  @override
  Future<void> writeBool(String key, bool value) async =>
      (await _prefs()).setBool(key, value);

  @override
  Future<void> remove(String key) async => (await _prefs()).remove(key);
}

/// Implementação em memória para testes unitários/widgets rápidos.
class InMemoryStorageService implements LocalStorageService {
  final Map<String, Object> _store = {};

  @override
  Future<String?> readString(String key) async => _store[key] as String?;

  @override
  Future<void> writeString(String key, String value) async => _store[key] = value;

  @override
  Future<bool?> readBool(String key) async => _store[key] as bool?;

  @override
  Future<void> writeBool(String key, bool value) async => _store[key] = value;

  @override
  Future<void> remove(String key) async => _store.remove(key);
}
