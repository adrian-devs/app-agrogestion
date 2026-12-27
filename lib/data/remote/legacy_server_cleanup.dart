import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Versiones anteriores permitían cambiar la IP del servidor desde la app y la
/// guardaban en el teléfono. Se borra ese valor para que SIEMPRE se use la
/// dirección fijada en el código (lib/core/api_config.dart).
Future<void> clearOldServerOverride() async {
  try {
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'agro_api_url');
    await storage.delete(key: 'agro_auth_url');
  } catch (_) {
    // no es crítico
  }
}
