import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Dónde se guardan los tokens y el perfil de la sesión. Nunca en SQLite ni
/// en preferencias normales: se cifran con el almacén seguro del sistema.
abstract class TokenStore {
  Future<String?> readAccess();
  Future<String?> readRefresh();
  Future<String?> readProfile();
  Future<void> save({required String access, String? refresh});
  Future<void> saveProfile(String json);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'agro_access_token';
  static const _refreshKey = 'agro_refresh_token';
  static const _profileKey = 'agro_profile';

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null; // almacén ilegible: se pedirá iniciar sesión otra vez
    }
  }

  @override
  Future<String?> readAccess() => _read(_accessKey);

  @override
  Future<String?> readRefresh() => _read(_refreshKey);

  @override
  Future<String?> readProfile() => _read(_profileKey);

  @override
  Future<void> save({required String access, String? refresh}) async {
    await _storage.write(key: _accessKey, value: access);
    if (refresh != null) await _storage.write(key: _refreshKey, value: refresh);
  }

  @override
  Future<void> saveProfile(String json) =>
      _storage.write(key: _profileKey, value: json);

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
      await _storage.delete(key: _profileKey);
    } catch (_) {}
  }
}
