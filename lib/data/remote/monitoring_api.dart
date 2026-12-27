import 'dart:convert';

import '../../core/api_config.dart';
import '../models/environmental_variable.dart';
import '../../logic/sync_mapper.dart';
import '../models/sync_models.dart';
import 'auth_service.dart';
import 'http_gateway.dart';

/// Error devuelto por el servidor (cuerpo {statusCode, message, requestId}).
class ApiException implements Exception {
  const ApiException(this.status, this.message,
      {this.requestId, this.retryAfterSeconds});

  final int status;
  final String message;
  final String? requestId;
  final int? retryAfterSeconds;

  /// Texto para el usuario, con el código de soporte si existe.
  String get userMessage =>
      requestId == null ? message : '$message (código de soporte: $requestId)';

  @override
  String toString() => 'ApiException($status): $message';
}

/// El token ya no sirve y no se pudo renovar: hay que iniciar sesión.
class SessionExpiredException implements Exception {
  const SessionExpiredException();
}

abstract class RemoteApi {
  /// GET /monitoreo/sensores?mac=...
  Future<List<RemoteSensor>> sensorsByMac(String mac);

  /// GET /monitoreo/sensores/:id/lecturas: una página del historial del
  /// servidor para un período (las más recientes primero).
  Future<RemotePage> readings({
    required int sensorId,
    required DateTime from,
    required DateTime to,
    int page = 1,
    int limit = 1000,
  });

  /// POST /monitoreo/lecturas/sincronizar (de 1 a 500 lecturas).
  /// Devuelve un resultado por lectura, en el mismo orden (campo `indice`).
  Future<List<RemoteResult>> syncReadings(List<SyncItem> items);
}

class MonitoringApi implements RemoteApi {
  MonitoringApi({required HttpGateway http, required AuthGate auth})
      : _http = http,
        _auth = auth;

  final HttpGateway _http;
  final AuthGate _auth;

  static final _macPattern = RegExp(r'^([0-9A-F]{2}:){5}[0-9A-F]{2}$');
  static const maxReadingsPerRequest = 500;

  String get _base => ApiConfig.trimSlash(ApiConfig.apiUrl);

  @override
  Future<List<RemoteSensor>> sensorsByMac(String mac) async {
    final upper = mac.toUpperCase();
    if (!_macPattern.hasMatch(upper)) {
      throw const ApiException(400, 'La MAC del ESP32 no tiene un formato válido.');
    }
    final url = Uri.parse('$_base/monitoreo/sensores')
        .replace(queryParameters: {'mac': upper});
    final res = await _authorized('GET', url);
    final map = _decodeMap(res.body);

    final list = map['sensores'];
    if (list is! List) throw _invalid();

    final sensors = <RemoteSensor>[];
    for (final s in list) {
      if (s is! Map<String, dynamic>) continue;
      final id = s['id'];
      final variable = s['tipo'] is String ? EnvVariable.fromCode(s['tipo'] as String) : null;
      if (id is! int || id <= 0 || variable == null) continue; // pH, luz, etc.

      final device = s['dispositivo'] is Map<String, dynamic>
          ? s['dispositivo'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final lote = s['lote'] is Map<String, dynamic>
          ? s['lote'] as Map<String, dynamic>
          : const <String, dynamic>{};
      sensors.add(RemoteSensor(
        id: id,
        variable: variable,
        mac: device['mac_address'] is String ? device['mac_address'] as String : null,
        deviceName: device['nombre'] is String ? device['nombre'] as String : null,
        loteId: lote['id'] is int ? lote['id'] as int : null,
        loteCodigo: lote['codigo'] is String ? lote['codigo'] as String : null,
        loteNombre: lote['nombre'] is String ? lote['nombre'] as String : null,
      ));
    }
    return sensors;
  }

  @override
  Future<RemotePage> readings({
    required int sensorId,
    required DateTime from,
    required DateTime to,
    int page = 1,
    int limit = 1000,
  }) async {
    if (sensorId <= 0 || page < 1 || limit < 1 || limit > 1000) {
      throw const ApiException(400, 'Parámetros de consulta fuera de rango.');
    }
    // Solo parámetros documentados; los números van solo con dígitos.
    final url = Uri.parse('$_base/monitoreo/sensores/$sensorId/lecturas').replace(
      queryParameters: {
        'desde': SyncMapper.isoUtc(from),
        'hasta': SyncMapper.isoUtc(to),
        'limite': '$limit',
        'pagina': '$page',
        'orden': 'desc',
      },
    );
    final res = await _authorized('GET', url);
    final map = _decodeMap(res.body);

    final list = map['lecturas'];
    if (list is! List) throw _invalid();

    int asInt(Object? v, int fallback) =>
        v is int ? v : (v is num ? v.toInt() : (int.tryParse('$v') ?? fallback));

    final items = <RemoteReading>[];
    for (final r in list) {
      if (r is! Map<String, dynamic>) continue;
      final raw = r['valor'];
      // numeric(10,2) puede llegar como número o como texto
      final value = raw is num ? raw.toDouble() : double.tryParse('$raw');
      final at = r['fecha_registro'] is String
          ? DateTime.tryParse(r['fecha_registro'] as String)
          : null;
      if (value == null || !value.isFinite || at == null) continue;
      items.add(RemoteReading(value: value, at: at.toUtc()));
    }
    return RemotePage(
      total: asInt(map['total'], items.length),
      page: asInt(map['pagina'], page),
      pages: asInt(map['paginas'], 1),
      items: items,
    );
  }

  @override
  Future<List<RemoteResult>> syncReadings(List<SyncItem> items) async {
    if (items.isEmpty || items.length > maxReadingsPerRequest) {
      throw const ApiException(400, 'Tanda de lecturas fuera de tamaño.');
    }
    // Cuerpo con SOLO el campo `lecturas`; los números van como números.
    final body = jsonEncode({'lecturas': items.map((i) => i.toJson()).toList()});
    final res = await _authorized(
      'POST',
      Uri.parse('$_base/monitoreo/lecturas/sincronizar'),
      body: body,
    );

    final map = _decodeMap(res.body);
    final raw = map['resultados'];
    if (raw is! List || raw.length != items.length) throw _invalid();

    final results = List<RemoteResult?>.filled(items.length, null);
    for (final r in raw) {
      if (r is! Map<String, dynamic>) throw _invalid();
      final index = r['indice'];
      if (index is! int || index < 0 || index >= items.length || results[index] != null) {
        throw _invalid();
      }
      final state = switch (r['estado']) {
        'aceptada' => RemoteState.accepted,
        'duplicada' => RemoteState.duplicate,
        'rechazada' => RemoteState.rejected,
        _ => throw _invalid(),
      };
      results[index] = RemoteResult(
        index: index,
        state: state,
        reason: r['motivo'] is String ? r['motivo'] as String : null,
      );
    }
    return results.cast<RemoteResult>();
  }

  /// Envía la petición con el token; si el servidor responde 401, renueva el
  /// token y reintenta UNA vez.
  Future<HttpResult> _authorized(String method, Uri url, {String? body}) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await _auth.validAccessToken(forceRefresh: attempt == 1);
      if (token == null) throw const SessionExpiredException();

      final res = await _http.send(
        method,
        url.toString(),
        headers: {
          'Accept': 'application/json',
          if (body != null) 'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token.trim()}',
        },
        body: body,
      );
      if (res.status == 401) continue;
      if (res.status == 200 || res.status == 201) return res;
      throw _errorFrom(res);
    }
    throw const SessionExpiredException();
  }

  ApiException _errorFrom(HttpResult res) {
    String? detail;
    String? requestId;
    try {
      final m = jsonDecode(res.body);
      if (m is Map<String, dynamic>) {
        final msg = m['message'];
        detail = msg is List ? msg.whereType<String>().join('; ') : (msg is String ? msg : null);
        requestId = m['requestId'] is String ? m['requestId'] as String : null;
      }
    } catch (_) {}

    final text = switch (res.status) {
      400 => 'El servidor rechazó los datos${detail == null ? '' : ': $detail'}.',
      403 => 'Tu usuario no tiene permiso para esta acción.',
      404 => 'No se encontró el recurso en el servidor.',
      413 || 415 => 'Error interno de la app al armar la solicitud.',
      429 => 'Demasiadas solicitudes al servidor. Se reintentará.',
      503 => 'El servidor no está disponible. Intenta más tarde.',
      _ => 'Error del servidor (código ${res.status}). Intenta más tarde.',
    };
    return ApiException(res.status, text,
        requestId: requestId, retryAfterSeconds: res.retryAfterSeconds);
  }

  Map<String, dynamic> _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    throw _invalid();
  }

  ApiException _invalid() =>
      const ApiException(502, 'La respuesta del servidor no tiene el formato esperado.');
}
