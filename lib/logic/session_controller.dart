import 'dart:async';

import 'package:flutter/foundation.dart';
import '../core/app_log.dart';

import '../data/models/user_profile.dart';
import '../data/remote/auth_service.dart';
import '../data/remote/http_gateway.dart';
import 'password_rules.dart';

enum SessionStatus { loading, signedOut, mustChangePassword, active }

/// Estado de la sesión del usuario para toda la app.
///
/// Offline-first: si ya hay una sesión guardada, la app abre sin pedir
/// internet. El servidor solo se consulta para actualizar permisos cuando hay
/// conexión.
class SessionController extends ChangeNotifier {
  SessionController({required AuthService auth, required InternetProbe probe})
      : _auth = auth,
        _probe = probe;

  final AuthService _auth;
  final InternetProbe _probe;

  SessionStatus _status = SessionStatus.loading;
  UserProfile? _profile;
  String? _notice;
  bool _disposed = false;

  SessionStatus get status => _status;
  UserProfile? get profile => _profile;

  /// Mensaje para mostrar en el login (por ejemplo, "tu sesión terminó").
  String? get notice => _notice;

  bool get canEditThresholds => _profile?.canConfigureRanges ?? false;

  /// Al abrir la app: restaura la sesión guardada, sin necesitar internet.
  Future<void> init() async {
    try {
      if (!await _auth.hasSession()) {
        _set(SessionStatus.signedOut);
        return;
      }
      _profile = await _auth.storedProfile();
      if (_profile == null) {
        // Hay tokens pero no el perfil (caso raro): se intenta recuperarlo.
        try {
          _profile = await _auth.fetchProfile();
        } catch (e) {
          appLog('Sesión', e);
          await _auth.clearSession();
          _set(SessionStatus.signedOut);
          return;
        }
      }
      _set(_profile!.debeCambiarClave
          ? SessionStatus.mustChangePassword
          : SessionStatus.active);
      unawaited(refreshProfile());
    } catch (e) {
      appLog('Error restaurando la sesión', e);
      _set(SessionStatus.signedOut);
    }
  }

  /// Actualiza el perfil y los permisos desde el servidor (si hay internet).
  Future<void> refreshProfile() async {
    if (_status != SessionStatus.active && _status != SessionStatus.mustChangePassword) {
      return;
    }
    try {
      if (!await _probe.hasInternet()) return;
      _profile = await _auth.fetchProfile();
      _notify();
    } on SessionEndedException {
      await expire('Tu sesión terminó. Inicia sesión de nuevo.');
    } catch (e) {
      appLog('Sesión', e);
      // sin conexión o servidor caído: se sigue con el perfil guardado
    }
  }

  bool _loggingIn = false;

  /// Devuelve un mensaje de error, o null si inició sesión.
  /// Valida los datos antes de llamar al servidor y no permite dos inicios de
  /// sesión a la vez (el servidor cuenta cada intento fallido).
  Future<String?> login(String correo, String password) async {
    if (_loggingIn) return 'Ya hay un inicio de sesión en curso.';
    if (!isValidEmail(correo)) return 'Ingrese un correo electrónico válido';
    if (password.isEmpty) return 'La contraseña es requerida';
    if (password.length > 128) return 'La contraseña es demasiado larga';
    _loggingIn = true;
    try {
      return await _doLogin(correo, password);
    } finally {
      _loggingIn = false;
    }
  }

  Future<String?> _doLogin(String correo, String password) async {
    try {
      final profile = await _auth.login(correo, password);
      _profile = profile;
      _notice = null;
      _set(profile.debeCambiarClave
          ? SessionStatus.mustChangePassword
          : SessionStatus.active);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } on NetworkUnavailable {
      return 'Sin conexión a internet. Para iniciar sesión necesitas conexión.';
    } catch (e) {
      appLog('Error al iniciar sesión', e);
      return 'No se pudo iniciar sesión. Intenta de nuevo.';
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    _profile = null;
    _notice = null;
    _set(SessionStatus.signedOut);
  }

  /// La sesión ya no sirve (por ejemplo, el servidor la dio por terminada).
  /// Las mediciones guardadas en el teléfono no se tocan.
  Future<void> expire(String message) async {
    if (_status == SessionStatus.signedOut) return;
    await _auth.clearSession();
    _profile = null;
    _notice = message;
    _set(SessionStatus.signedOut);
  }

  /// Pide al servidor el código de verificación del primer ingreso.
  Future<({String? error, bool verified, String? email})> sendVerificationCode() async {
    try {
      final info = await _auth.sendVerificationCode();
      return (error: null, verified: info.alreadyVerified, email: info.email);
    } on SessionEndedException {
      await expire('Tu sesión terminó. Inicia sesión de nuevo.');
      return (error: 'Tu sesión terminó.', verified: false, email: null);
    } on AuthException catch (e) {
      return (error: e.message, verified: false, email: null);
    } on NetworkUnavailable {
      return (error: 'Sin conexión a internet.', verified: false, email: null);
    } catch (e) {
      appLog('Sesión', e);
      return (error: 'No se pudo enviar el código.', verified: false, email: null);
    }
  }

  /// Cambia la contraseña. Devuelve un mensaje de error, o null si salió bien.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    String? code,
  }) async {
    try {
      final updated = await _auth.changePassword(
          currentPassword: currentPassword, newPassword: newPassword, code: code);
      if (updated != null) _profile = updated;
      if (_status == SessionStatus.mustChangePassword) _set(SessionStatus.active);
      _notify();
      return null;
    } on SessionEndedException {
      await expire('Tu sesión terminó. Inicia sesión de nuevo.');
      return 'Tu sesión terminó.';
    } on AuthException catch (e) {
      return e.message;
    } on NetworkUnavailable {
      return 'Sin conexión a internet. Para cambiar la contraseña necesitas conexión.';
    } catch (e) {
      appLog('Sesión', e);
      return 'No se pudo cambiar la contraseña.';
    }
  }

  /// Devuelve (error, mensaje de éxito).
  Future<({String? error, String? message})> requestRecovery(String correo) async {
    try {
      final message = await _auth.requestRecovery(correo);
      return (error: null, message: message);
    } on AuthException catch (e) {
      return (error: e.message, message: null);
    } on NetworkUnavailable {
      return (error: 'Sin conexión a internet.', message: null);
    } catch (e) {
      appLog('Sesión', e);
      return (error: 'No se pudo enviar la solicitud.', message: null);
    }
  }

  Future<String?> resetPassword({required String token, required String newPassword}) async {
    try {
      await _auth.resetPassword(token: token, newPassword: newPassword);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } on NetworkUnavailable {
      return 'Sin conexión a internet.';
    } catch (e) {
      appLog('Sesión', e);
      return 'No se pudo cambiar la contraseña.';
    }
  }

  void _set(SessionStatus s) {
    _status = s;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
