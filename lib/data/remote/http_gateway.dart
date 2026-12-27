import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class HttpResult {
  const HttpResult(this.status, this.body, {this.retryAfterSeconds});

  final int status;
  final String body;
  final int? retryAfterSeconds;
}

/// No hay internet (o se cortó durante la petición). No es un error de datos:
/// las mediciones siguen pendientes y se reintentan después.
class NetworkUnavailable implements Exception {
  const NetworkUnavailable([this.message = 'Sin conexión a internet.']);

  final String message;

  @override
  String toString() => 'NetworkUnavailable: $message';
}

abstract class InternetProbe {
  Future<bool> hasInternet();
}

abstract class HttpGateway implements InternetProbe {
  Future<HttpResult> send(
    String method,
    String url, {
    Map<String, String> headers = const {},
    String? body,
  });
}

/// En Android las peticiones salen por la red que SÍ tiene internet (datos
/// móviles o un Wi-Fi con internet), aunque la app esté enlazada al Wi-Fi del
/// ESP32 (que no tiene internet). Así se puede sincronizar mientras se sigue
/// recibiendo datos del ESP32. En otras plataformas se usa dart:io.
class NativeHttpGateway implements HttpGateway {
  static const _channel = MethodChannel('agrogestion/network');
  static const _timeout = Duration(seconds: 20);

  @override
  Future<bool> hasInternet() async {
    try {
      if (Platform.isAndroid) {
        return await _channel.invokeMethod<bool>('hasInternet') ?? false;
      }
      final r = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return r.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<HttpResult> send(
    String method,
    String url, {
    Map<String, String> headers = const {},
    String? body,
  }) async {
    try {
      if (Platform.isAndroid) {
        final res = await _channel.invokeMapMethod<String, Object?>(
          'httpRequest',
          {
            'method': method,
            'url': url,
            'headers': headers,
            'body': body,
            'timeoutMs': _timeout.inMilliseconds,
          },
        );
        if (res == null) throw const NetworkUnavailable();
        return HttpResult(
          res['status'] as int,
          (res['body'] as String?) ?? '',
          retryAfterSeconds: int.tryParse('${res['retryAfter'] ?? ''}'),
        );
      }
      return await _sendWithDartIo(method, url, headers, body);
    } on PlatformException catch (e) {
      throw NetworkUnavailable(e.message ?? 'No se pudo comunicar con el servidor.');
    } on TimeoutException {
      throw const NetworkUnavailable('El servidor no respondió a tiempo.');
    } on IOException {
      throw const NetworkUnavailable('No se pudo comunicar con el servidor.');
    }
  }

  Future<HttpResult> _sendWithDartIo(
      String method, String url, Map<String, String> headers, String? body) async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.openUrl(method, Uri.parse(url)).timeout(_timeout);
      request.followRedirects = false;
      headers.forEach(request.headers.set);
      if (body != null) request.add(utf8.encode(body));
      final response = await request.close().timeout(_timeout);
      final text = await response.transform(utf8.decoder).join().timeout(_timeout);
      return HttpResult(
        response.statusCode,
        text,
        retryAfterSeconds: int.tryParse(response.headers.value('retry-after') ?? ''),
      );
    } finally {
      client.close(force: true);
    }
  }
}
