import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import '../../core/api_config.dart';
import '../models/user_profile.dart';
import 'http_gateway.dart';
import 'token_store.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.status});

  final String message;
  final int? status;

  @override
  String toString() => 'AuthException($status): $message';
}

/// La sesión terminó (venció, la cerraron en otro celular o la cuenta se
/// desactivó): hay que iniciar sesión otra vez.
class SessionEndedException extends AuthException {
  const SessionEndedException()
      : super('Tu sesión terminó. Inicia sesión de nuevo.', status: 401);
}

class VerificationInfo {
  const VerificationInfo({required this.alreadyVerified, this.email});
  final bool alreadyVerified;
  final String? email;
}

/// Lo que necesitan los demás servicios (sincronización) de la sesión.
abstract class AuthGate {
  Future<bool> hasSession();

  /// Token de acceso listo para usar, o null si hay que iniciar sesión.
  /// Lo renueva antes si está por vencer (dura 1 h) o si se pide [forceRefresh].
  Future<String?> validAccessToken({bool forceRefresh = false});
}

enum _Refresh { ok, invalid }

/// Cliente del backend de login (contrato del README de backend-login).
class AuthService implements AuthGate {
  AuthService({
    required HttpGateway http,
    required TokenStore store,
    String? Function()? configCheck,
  })  : _http = http,
        _store = store,
        _configCheck = configCheck ?? ApiConfig.validate;

  final HttpGateway _http;
  final TokenStore _store;
  final String? Function() _configCheck;

  static const _json = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  static final _jwt = RegExp(r'^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]*$');

  // El refresh token rota en cada uso: dos renovaciones a la vez invalidarían
  // la sesión. Se comparte una sola renovación en curso.
  Future<_Refresh>? _refreshing;

  String get _base => ApiConfig.trimSlash(ApiConfig.authUrl);

  String get _deviceName =>
      Platform.isAndroid ? 'agrogestion (Android)' : 'agrogestion (${Platform.operatingSystem})';

  // ------------------------------------------------------------ sesión

  @override
  Future<bool> hasSession() async {
    final t = await _store.readAccess();
    return t != null && t.trim().isNotEmpty;
  }

  Future<UserProfile?> storedProfile() async {
    final raw = await _store.readProfile();
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw);
      return m is Map<String, dynamic> ? UserProfile.fromJson(m) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() => _store.clear();

  /// POST /auth/login (cliente móvil: devuelve access y refresh token).
  Future<UserProfile> login(String correo, String password) async {
    final config = _configCheck();
    if (config != null) throw AuthException(config);
    final email = correo.trim().toLowerCase();
    if (email.isEmpty || password.isEmpty) {
      throw const AuthException('Escribe tu correo y tu contraseña.');
    }

    final res = await _http.send(
      'POST',
      '$_base/auth/login',
      headers: _json,
      body: jsonEncode({
        'correo': email,
        'password': password,
        'cliente': 'movil',
        'dispositivo': _deviceName,
      }),
    );
    if (res.status != 200 && res.status != 201) throw _errorFrom(res);

    final map = _decodeMap(res.body);
    final access = map['access_token'];
    final refresh = map['refresh_token'];
    final usuario = map['usuario'];
    if (access is! String ||
        !_jwt.hasMatch(access.trim()) ||
        refresh is! String ||
        refresh.trim().isEmpty ||
        usuario is! Map<String, dynamic>) {
      throw const AuthException('Respuesta de acceso no válida.');
    }

    final profile = UserProfile.fromJson({
      ...usuario,
      'debe_cambiar_clave': map['debe_cambiar_clave'] ?? usuario['debe_cambiar_clave'],
    });
    await _store.save(access: access.trim(), refresh: refresh.trim());
    await _store.saveProfile(jsonEncode(profile.toJson()));
    return profile;
  }

  /// GET /auth/me: perfil y permisos actuales.
  Future<UserProfile> fetchProfile() async {
    final res = await _authorized('GET', '/auth/me');
    final map = _decodeMap(res.body);
    final profile = UserProfile.fromJson(map);
    await _store.saveProfile(jsonEncode(profile.toJson()));
    return profile;
  }

  /// POST /auth/logout (si hay internet) y borra la sesión del teléfono.
  /// Cerrar sesión nunca falla: lo local siempre se borra.
  Future<void> logout() async {
    try {
      if (await _http.hasInternet()) {
        final token = (await _store.readAccess())?.trim();
        if (token != null && token.isNotEmpty) {
          await _http.send('POST', '$_base/auth/logout',
              headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'});
        }
      }
    } catch (_) {
      // sin conexión o servidor caído: igual se cierra en el teléfono
    } finally {
      await clearSession();
    }
  }

  // ------------------------------------------------- primer ingreso / clave

  /// POST /auth/verificacion/enviar: manda un código de 6 dígitos al correo.
  Future<VerificationInfo> sendVerificationCode() async {
    final res = await _authorized('POST', '/auth/verificacion/enviar');
    final map = _decodeMap(res.body);
    return VerificationInfo(
      alreadyVerified: map['verificado'] == true,
      email: map['correo'] is String ? map['correo'] as String : null,
    );
  }

  /// POST /auth/cambiar-clave. En el primer ingreso (correo sin verificar)
  /// el servidor exige además el código de 6 dígitos.
  Future<UserProfile?> changePassword({
    required String currentPassword,
    required String newPassword,
    String? code,
  }) async {
    await _authorized('POST', '/auth/cambiar-clave', body: {
      'claveActual': currentPassword,
      'nuevaClave': newPassword,
      if (code != null && code.isNotEmpty) 'codigo': code,
    });

    final stored = await storedProfile();
    if (stored == null) return null;
    final updated = stored.copyWith(
      debeCambiarClave: false,
      correoVerificado: (code != null && code.isNotEmpty) ? true : stored.correoVerificado,
    );
    await _store.saveProfile(jsonEncode(updated.toJson()));
    return updated;
  }

  // ------------------------------------------------------- recuperación

  /// POST /auth/recuperar: el servidor responde lo mismo exista o no el correo.
  Future<String> requestRecovery(String correo) async {
    final config = _configCheck();
    if (config != null) throw AuthException(config);
    final res = await _http.send(
      'POST',
      '$_base/auth/recuperar',
      headers: _json,
      body: jsonEncode({'correo': correo.trim().toLowerCase()}),
    );
    if (res.status != 200 && res.status != 201) throw _errorFrom(res);
    final map = _decodeMap(res.body);
    return map['message'] is String
        ? map['message'] as String
        : 'Si el correo está registrado, recibirás un enlace de recuperación.';
  }

  /// POST /auth/reset-password con el token que llega en el enlace del correo.
  Future<void> resetPassword({required String token, required String newPassword}) async {
    final config = _configCheck();
    if (config != null) throw AuthException(config);
    final res = await _http.send(
      'POST',
      '$_base/auth/reset-password',
      headers: _json,
      body: jsonEncode({'token': token, 'newPassword': newPassword}),
    );
    if (res.status != 200 && res.status != 201) throw _errorFrom(res);
  }

  // ------------------------------------------------------------- tokens

  @override
  Future<String?> validAccessToken({bool forceRefresh = false}) async {
    final stored = await _store.readAccess();
    if (stored == null || stored.trim().isEmpty) return null;
    final access = stored.trim();

    final exp = _expiry(access);
    final now = DateTime.now().toUtc();
    final expiring = exp != null && exp.difference(now) < const Duration(minutes: 2);
    if (!forceRefresh && !expiring) return access;

    try {
      final result = await _refresh();
      if (result == _Refresh.ok) return (await _store.readAccess())?.trim();
      return null; // el servidor dio la sesión por terminada
    } catch (_) {
      // Sin conexión o servidor caído: si el token aún no venció, se usa.
      if (!forceRefresh && exp != null && exp.isAfter(now)) return access;
      rethrow;
    }
  }

  Future<_Refresh> _refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<_Refresh> _doRefresh() async {
    final refresh = (await _store.readRefresh())?.trim();
    if (refresh == null || refresh.isEmpty) {
      await clearSession();
      return _Refresh.invalid;
    }
    final res = await _http.send(
      'POST',
      '$_base/auth/refresh',
      headers: _json,
      body: jsonEncode({'refresh_token': refresh}),
    );

    if (res.status == 200 || res.status == 201) {
      final map = _decodeMap(res.body);
      final access = map['access_token'];
      final newRefresh = map['refresh_token'];
      if (access is! String ||
          !_jwt.hasMatch(access.trim()) ||
          newRefresh is! String ||
          newRefresh.trim().isEmpty) {
        throw const AuthException('Respuesta de renovación no válida.');
      }
      // El refresh token anterior deja de servir: se guardan los dos nuevos.
      await _store.save(access: access.trim(), refresh: newRefresh.trim());
      return _Refresh.ok;
    }
    if (res.status == 400 || res.status == 401) {
      await clearSession(); // sesión terminada
      return _Refresh.invalid;
    }
    throw _errorFrom(res);
  }

  /// Petición con el token; si el servidor responde 401, renueva y reintenta
  /// UNA vez. Si sigue el 401, la sesión terminó.
  Future<HttpResult> _authorized(String method, String path, {Object? body}) async {
    final config = _configCheck();
    if (config != null) throw AuthException(config);

    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await validAccessToken(forceRefresh: attempt == 1);
      if (token == null) throw const SessionEndedException();

      final res = await _http.send(
        method,
        '$_base$path',
        headers: {
          'Accept': 'application/json',
          if (body != null) 'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body == null ? null : jsonEncode(body),
      );
      if (res.status == 401) continue;
      if (res.status == 200 || res.status == 201) return res;
      throw _errorFrom(res);
    }
    await clearSession();
    throw const SessionEndedException();
  }

  // ------------------------------------------------------------ errores

  /// Los errores llegan como {success:false, statusCode, message}; `message`
  /// puede ser texto o una lista (validación): se muestra el primero.
  AuthException _errorFrom(HttpResult res) {
    String? msg;
    try {
      final m = jsonDecode(res.body);
      if (m is Map<String, dynamic>) {
        final x = m['message'];
        if (x is List && x.isNotEmpty) {
          msg = '${x.first}';
        } else if (x is String && x.isNotEmpty) {
          msg = x;
        }
      }
    } catch (_) {}

    final text = switch (res.status) {
      429 => 'Demasiados intentos. Espera un minuto e inténtalo de nuevo.',
      500 => 'El servidor de acceso tuvo un error. Intenta más tarde.',
      _ => msg ??
          (res.status >= 500
              ? 'El servidor de acceso no responde (código ${res.status}). Intenta más tarde.'
              : 'No se pudo completar la solicitud (código ${res.status}).'),
    };
    return AuthException(text, status: res.status);
  }

  Map<String, dynamic> _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    throw const AuthException('Respuesta del servidor no válida.');
  }

  static DateTime? _expiry(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return null;
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final exp = (jsonDecode(payload) as Map<String, dynamic>)['exp'];
      if (exp is num) {
        return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
      }
    } catch (_) {}
    return null;
  }
}
