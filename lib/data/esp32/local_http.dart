import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../remote/http_gateway.dart';

/// Petición HTTP al ESP32 (red local, sin internet).
///
/// En Android la petición sale por el Wi-Fi conectado, elegido en el momento y
/// solo para esa conexión (código nativo en MainActivity.kt). Antes se fijaba
/// toda la app a una red; al pasar del Wi-Fi del ESP32 al Wi-Fi del aula esa
/// red fija dejaba de existir y las demás conexiones fallaban.
class LocalHttp {
  static const _channel = MethodChannel('agrogestion/network');

  static Future<HttpResult> get(String url,
      {Duration timeout = const Duration(seconds: 3)}) async {
    try {
      if (Platform.isAndroid) {
        final res = await _channel
            .invokeMapMethod<String, Object?>('localRequest', {
          'method': 'GET',
          'url': url,
          'headers': {'Accept': 'application/json'},
          'timeoutMs': timeout.inMilliseconds,
        }).timeout(timeout + const Duration(seconds: 2));
        if (res == null) throw const NetworkUnavailable();
        return HttpResult(res['status'] as int, (res['body'] as String?) ?? '');
      }
      return await _getWithDartIo(url, timeout);
    } on PlatformException catch (e) {
      throw NetworkUnavailable(e.message ?? 'No se pudo comunicar con el ESP32.');
    } on TimeoutException {
      throw const NetworkUnavailable('El ESP32 no respondió a tiempo.');
    } on IOException {
      throw const NetworkUnavailable('No se pudo comunicar con el ESP32.');
    }
  }

  static Future<HttpResult> _getWithDartIo(String url, Duration timeout) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(Uri.parse(url)).timeout(timeout);
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      return HttpResult(response.statusCode, body);
    } finally {
      client.close(force: true);
    }
  }
}
