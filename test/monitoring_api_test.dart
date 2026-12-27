// Formato exacto de las solicitudes al backend y manejo de sus errores.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/models/sync_models.dart';
import 'package:agrogestion/data/remote/auth_service.dart';
import 'package:agrogestion/data/remote/http_gateway.dart';
import 'package:agrogestion/data/remote/monitoring_api.dart';

class Req {
  Req(this.method, this.url, this.headers, this.body);
  final String method;
  final String url;
  final Map<String, String> headers;
  final String? body;
}

class FakeGateway implements HttpGateway {
  final List<Req> requests = [];
  final List<HttpResult> queue = [];

  @override
  Future<bool> hasInternet() async => true;

  @override
  Future<HttpResult> send(String method, String url,
      {Map<String, String> headers = const {}, String? body}) async {
    requests.add(Req(method, url, headers, body));
    return queue.removeAt(0);
  }
}

class FakeAuth implements AuthGate {
  int forced = 0;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<String?> validAccessToken({bool forceRefresh = false}) async {
    if (forceRefresh) {
      forced++;
      return 'nuevo.token.firma';
    }
    return '  viejo.token.firma \n'; // con espacios y salto de línea
  }
}

void main() {
  late FakeGateway http;
  late FakeAuth auth;
  late MonitoringApi api;

  const item = SyncItem(sensorId: 11, value: 28.5, recordedAt: '2026-11-20T10:30:05Z');
  String okBody(int n) => jsonEncode({
        'total': n,
        'resultados': [
          for (var i = 0; i < n; i++) {'indice': i, 'estado': 'aceptada'}
        ],
      });

  setUp(() {
    http = FakeGateway();
    auth = FakeAuth();
    api = MonitoringApi(http: http, auth: auth);
  });

  group('POST /monitoreo/lecturas/sincronizar', () {
    test('Content-Type JSON, token limpio y cuerpo con solo "lecturas"', () async {
      http.queue.add(HttpResult(200, okBody(1)));
      await api.syncReadings([item]);

      final r = http.requests.single;
      expect(r.method, 'POST');
      expect(r.url, endsWith('/monitoreo/lecturas/sincronizar'));
      expect(r.headers['Content-Type'], 'application/json');
      expect(r.headers['Authorization'], 'Bearer viejo.token.firma');

      final body = jsonDecode(r.body!) as Map<String, dynamic>;
      expect(body.keys, ['lecturas']);
      final l = (body['lecturas'] as List).single as Map<String, dynamic>;
      expect(l.keys.toSet(), {'sensor_id', 'valor', 'fecha_registro'});
      expect(l['sensor_id'], isA<int>());
      expect(l['valor'], isA<num>());
    });

    test('devuelve un resultado por lectura según su índice', () async {
      http.queue.add(HttpResult(
          200,
          jsonEncode({
            'resultados': [
              {'indice': 1, 'estado': 'duplicada'},
              {'indice': 0, 'estado': 'rechazada', 'motivo': 'Sensor inválido'},
            ]
          })));
      final r = await api.syncReadings([item, item]);
      expect(r[0].state, RemoteState.rejected);
      expect(r[0].reason, 'Sensor inválido');
      expect(r[1].state, RemoteState.duplicate);
    });

    test('una respuesta con tamaño distinto se considera inválida', () async {
      http.queue.add(HttpResult(200, okBody(1)));
      expect(() => api.syncReadings([item, item]), throwsA(isA<ApiException>()));
    });

    test('no envía tandas vacías ni de más de 500 lecturas', () async {
      expect(() => api.syncReadings([]), throwsA(isA<ApiException>()));
      expect(() => api.syncReadings(List.filled(501, item)), throwsA(isA<ApiException>()));
      expect(http.requests, isEmpty);
    });

    test('con 401 renueva el token y reintenta UNA vez', () async {
      http.queue
        ..add(const HttpResult(401, '{"statusCode":401}'))
        ..add(HttpResult(200, okBody(1)));
      await api.syncReadings([item]);
      expect(http.requests, hasLength(2));
      expect(http.requests[1].headers['Authorization'], 'Bearer nuevo.token.firma');
      expect(auth.forced, 1);
    });

    test('si sigue el 401 pide iniciar sesión', () async {
      http.queue
        ..add(const HttpResult(401, '{}'))
        ..add(const HttpResult(401, '{}'));
      expect(() => api.syncReadings([item]), throwsA(isA<SessionExpiredException>()));
    });

    test('el 429 conserva el tiempo de espera indicado', () async {
      http.queue.add(const HttpResult(429, '{"statusCode":429}', retryAfterSeconds: 9));
      try {
        await api.syncReadings([item]);
        fail('debía lanzar');
      } on ApiException catch (e) {
        expect(e.status, 429);
        expect(e.retryAfterSeconds, 9);
      }
    });

    test('el mensaje de error incluye el código de soporte', () async {
      http.queue.add(const HttpResult(
          400, '{"statusCode":400,"message":["a falla","b falla"],"requestId":"req-7"}'));
      try {
        await api.syncReadings([item]);
        fail('debía lanzar');
      } on ApiException catch (e) {
        expect(e.userMessage, contains('a falla; b falla'));
        expect(e.userMessage, contains('req-7'));
      }
    });
  });

  group('GET /monitoreo/sensores', () {
    test('envía la MAC como único parámetro y se queda con temperatura y humedad',
        () async {
      http.queue.add(HttpResult(
          200,
          jsonEncode({
            'sensores': [
              {
                'id': 1,
                'tipo': 'TEMPERATURA',
                'dispositivo': {'id': 5, 'nombre': 'ESP32-01', 'mac_address': 'AA:BB:CC:DD:EE:FF'},
                'lote': {'id': 2, 'codigo': 'L001', 'nombre': 'Lote Norte'},
              },
              {'id': 2, 'tipo': 'HUMEDAD', 'dispositivo': {'mac_address': 'AA:BB:CC:DD:EE:FF'}},
              {'id': 3, 'tipo': 'PH'},
            ]
          })));
      final sensors = await api.sensorsByMac('aa:bb:cc:dd:ee:ff');

      final uri = Uri.parse(http.requests.single.url);
      expect(uri.queryParameters, {'mac': 'AA:BB:CC:DD:EE:FF'});
      expect(sensors.map((s) => s.id), [1, 2]);
      expect(sensors.first.loteCodigo, 'L001');
    });

    test('rechaza una MAC mal formada sin llamar al servidor', () async {
      expect(() => api.sensorsByMac('12345'), throwsA(isA<ApiException>()));
      expect(http.requests, isEmpty);
    });
  });
}
