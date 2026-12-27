import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/api_config.dart';

/// IP del servidor guardada en el teléfono (solo en desarrollo).
class ServerSettings {
  static const _storage = FlutterSecureStorage();
  static const _apiKey = 'agro_api_url';
  static const _authKey = 'agro_auth_url';

  static const authPort = 3001;
  static const apiPort = 3002;

  /// Carga la dirección guardada. Se llama al abrir la app.
  static Future<void> load() async {
    if (!ApiConfig.canOverride) return;
    try {
      final api = await _storage.read(key: _apiKey);
      final auth = await _storage.read(key: _authKey);
      ApiConfig.setOverride(api: api, auth: auth);
    } catch (_) {}
  }

  static final _host = RegExp(r'^[A-Za-z0-9.\-]+$');

  static bool isValidHost(String host) =>
      host.isNotEmpty &&
      host.length <= 253 &&
      _host.hasMatch(host) &&
      !host.startsWith('.') &&
      !host.endsWith('.') &&
      !host.contains('..');

  static String loginUrl(String host) => 'http://$host:$authPort';
  static String monitoringUrl(String host) => 'http://$host:$apiPort';

  /// Usa la misma IP para el login (3001) y el monitoreo (3002).
  static Future<void> saveHost(String host) async {
    final api = monitoringUrl(host);
    final auth = loginUrl(host);
    await _storage.write(key: _apiKey, value: api);
    await _storage.write(key: _authKey, value: auth);
    ApiConfig.setOverride(api: api, auth: auth);
  }

  static Future<void> reset() async {
    try {
      await _storage.delete(key: _apiKey);
      await _storage.delete(key: _authKey);
    } catch (_) {}
    ApiConfig.setOverride();
  }

  /// IP o nombre actual, para mostrarlo en el cuadro de configuración.
  static String currentHost() => Uri.tryParse(ApiConfig.apiUrl)?.host ?? '';
}
