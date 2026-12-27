import 'package:flutter/foundation.dart';

/// Dirección del servidor al que se conecta la aplicación.
///
/// Los usuarios (estudiantes y docentes) NO la ven ni la cambian: está fijada
/// en el código. Si el servidor cambia de dirección, se edita AQUÍ y se
/// vuelve a generar la aplicación.
class ApiConfig {
  // ======================================================================
  //  DIRECCIÓN DEL SERVIDOR  ->  EDITAR SOLO ESTAS DOS LÍNEAS
  //
  //  - Servidor de inicio de sesión (puerto 3001)
  //  - Servidor de monitoreo y sincronización (puerto 3002)
  //
  //  Para la versión final (release) las direcciones deben empezar por
  //  https:// ; con http:// la aplicación se negará a conectarse.
  // ======================================================================
  static const String _defaultAuthUrl = 'http://192.168.100.9:3001';
  static const String _defaultApiUrl = 'http://192.168.100.9:3002';
  // ======================================================================

  // Opcional al compilar: --dart-define=API_URL=... --dart-define=AUTH_URL=...
  // (si se indican, tienen prioridad sobre las direcciones de arriba).
  static const _envApi = String.fromEnvironment('API_URL');
  static const _envAuth = String.fromEnvironment('AUTH_URL');

  // Solo para pruebas automáticas; la aplicación nunca lo usa.
  static String? _apiOverride;
  static String? _authOverride;

  @visibleForTesting
  static void setOverride({String? api, String? auth}) {
    _apiOverride = api;
    _authOverride = auth;
  }

  static String _pick(String? override, String env, String fallback) {
    if (!kReleaseMode && override != null) return override;
    return env.isNotEmpty ? env : fallback;
  }

  /// Servidor de monitoreo y sincronización.
  static String get apiUrl => _pick(_apiOverride, _envApi, _defaultApiUrl);

  /// Servidor de inicio de sesión.
  static String get authUrl => _pick(_authOverride, _envAuth, _defaultAuthUrl);

  /// null si todo está bien; si no, un mensaje para el usuario.
  static String? validate() {
    if (apiUrl.isEmpty || authUrl.isEmpty) {
      return 'La aplicación no tiene configurada la dirección del servidor.';
    }
    final invalid = _checkUrl(apiUrl) ?? _checkUrl(authUrl);
    if (invalid != null) return invalid;
    // HTTP sin cifrar solo en desarrollo. La versión final exige https.
    if (kReleaseMode &&
        (!apiUrl.startsWith('https://') || !authUrl.startsWith('https://'))) {
      return 'Esta versión de la aplicación no está configurada para conectarse '
          'de forma segura (https). Avisa al docente.';
    }
    return null;
  }

  /// La dirección debe ser http(s) con un servidor, sin usuario ni contraseña
  /// escritos en la URL.
  static String? _checkUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'La dirección del servidor no es válida.';
    }
    if (uri.userInfo.isNotEmpty) {
      return 'La dirección del servidor no debe incluir usuario ni contraseña.';
    }
    return null;
  }

  static String trimSlash(String url) => url.replaceAll(RegExp(r'/+$'), '');
}
