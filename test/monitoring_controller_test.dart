// Conexión con el ESP32: reconexión automática al pasar de una red a otra.
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/core/connection_status.dart';
import 'package:agrogestion/data/esp32/esp32_client.dart';
import 'package:agrogestion/data/local/measurement_repository.dart';
import 'package:agrogestion/data/models/environmental_measurement.dart';
import 'package:agrogestion/logic/monitoring_controller.dart';

class FakeClient implements Esp32Client {
  /// Cuántas veces responde "no hay ESP32" antes de aparecer.
  int failuresLeft;
  int statusCalls = 0;

  FakeClient({this.failuresLeft = 0});

  @override
  Future<String> getStatus() async {
    statusCalls++;
    if (failuresLeft > 0) {
      failuresLeft--;
      throw const Esp32Exception(
          Esp32ErrorKind.unreachable, 'No se pudo comunicar con el ESP32.');
    }
    return '{"dispositivo":"esp32-guanabana","mac":"AA:BB:CC:DD:EE:FF","version":1}';
  }

  @override
  Future<String> getMeasurement() async =>
      '{"seq":1,"temperatura":25.5,"humedadSuelo":60}';

  @override
  void close() {}
}

class FakeRepo implements MeasurementRepository {
  int saves = 0;

  @override
  Future<int> ensureDevice(String mac) async => 1;
  @override
  Future<bool> save(int deviceId, EnvironmentalMeasurement measurement,
      {int? seq}) async {
    saves++;
    return true;
  }
  @override
  Future<List<EnvironmentalMeasurement>> getPage(
          {int limit = 30, DateTime? before}) async =>
      [];
  @override
  Future<int> count() async => 0;
}

void main() {
  const wait = Duration(milliseconds: 120);
  _extraTests();

  MonitoringController build(FakeClient client) => MonitoringController(
        client: client,
        repository: FakeRepo(),
        pollInterval: const Duration(hours: 1),
        retryEvery: const Duration(milliseconds: 20),
      );

  test('sin ESP32 queda desconectado y, cuando aparece la red, entra solo',
      () async {
    final client = FakeClient(failuresLeft: 3);
    final c = build(client);

    await c.connect();
    expect(c.status, ConnectionStatus.disconnected);

    await Future<void>.delayed(wait); // reintentos automáticos
    expect(c.status, ConnectionStatus.connected);
    expect(client.statusCalls, greaterThan(3));
    expect(c.latest!.temperature, 25.5);
    c.dispose();
  });

  test('los reintentos automáticos no muestran "Conectando…" cada vez', () async {
    final client = FakeClient(failuresLeft: 100);
    final c = build(client);
    final seen = <ConnectionStatus>[];
    c.addListener(() => seen.add(c.status));

    await c.connect(); // este sí muestra "Conectando…"
    seen.clear();
    await Future<void>.delayed(wait);

    expect(client.statusCalls, greaterThan(2)); // sí reintentó
    expect(seen.where((s) => s == ConnectionStatus.connecting), isEmpty);
    expect(c.status, ConnectionStatus.disconnected);
    c.dispose();
  });

  test('con la app en segundo plano no reintenta (ahorra batería)', () async {
    final client = FakeClient(failuresLeft: 100);
    final c = build(client);

    await c.connect();
    c.pause();
    final calls = client.statusCalls;
    await Future<void>.delayed(wait);
    expect(client.statusCalls, calls);

    c.resume(); // al volver a la app busca de nuevo
    await Future<void>.delayed(wait);
    expect(client.statusCalls, greaterThan(calls));
    c.dispose();
  });

  test('un ESP32 distinto o con respuesta rara es un error, no se reintenta solo',
      () async {
    final client = _WrongDevice();
    final c = build(client);
    await c.connect();
    expect(c.status, ConnectionStatus.error);
    await Future<void>.delayed(wait);
    expect(client.calls, 1);
    c.dispose();
  });

  test('al cerrar la pantalla no quedan reintentos pendientes', () async {
    final client = FakeClient(failuresLeft: 100);
    final c = build(client);
    await c.connect();
    c.dispose();
    final calls = client.statusCalls;
    await Future<void>.delayed(wait);
    expect(client.statusCalls, calls);
  });
}

class _SlowClient extends FakeClient {
  @override
  Future<String> getStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 40));
    return super.getStatus();
  }
}

void _extraTests() {
  const wait = Duration(milliseconds: 150);

  test('CP14: la misma medición (mismo seq) se guarda una sola vez', () async {
    final repo = FakeRepo();
    final c = MonitoringController(
      client: FakeClient(), // siempre devuelve seq 1
      repository: repo,
      pollInterval: const Duration(milliseconds: 15),
      saveInterval: Duration.zero, // sin espera: solo el seq evita duplicados
    );
    await c.connect();
    await Future<void>.delayed(wait); // varias consultas con el mismo seq
    expect(repo.saves, 1);
    c.dispose();
  });

  test('un dato viejo ya no se presenta como actual', () async {
    final c = MonitoringController(
      client: FakeClient(),
      repository: FakeRepo(),
      pollInterval: const Duration(hours: 1),
      staleAfter: const Duration(milliseconds: 60),
      retryEvery: const Duration(hours: 1),
    );
    await c.connect();
    expect(c.latest, isNotNull);
    expect(c.isStale, isFalse); // recién recibido

    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(c.isStale, isTrue); // conectado, pero sin lecturas nuevas
    c.dispose();
  });

  test('al perder la conexión el último valor queda marcado como obsoleto',
      () async {
    final client = FakeClient();
    final c = MonitoringController(
      client: client,
      repository: FakeRepo(),
      pollInterval: const Duration(hours: 1),
      retryEvery: const Duration(hours: 1),
    );
    await c.connect();
    expect(c.isStale, isFalse);

    client.failuresLeft = 5;
    await c.connect(); // ya no encuentra al ESP32
    expect(c.status, ConnectionStatus.disconnected);
    expect(c.latest, isNotNull); // se conserva para mostrarlo atenuado
    expect(c.isStale, isTrue);
    c.dispose();
  });

  test('dos conexiones a la vez al ESP32 hacen una sola', () async {
    final client = _SlowClient();
    final c = MonitoringController(
      client: client,
      repository: FakeRepo(),
      pollInterval: const Duration(hours: 1),
    );
    await Future.wait([c.connect(), c.connect(), c.connect()]);
    expect(client.statusCalls, 1);
    c.dispose();
  });
}

class _WrongDevice implements Esp32Client {
  int calls = 0;
  @override
  Future<String> getStatus() async {
    calls++;
    return '{"dispositivo":"otro-equipo"}';
  }

  @override
  Future<String> getMeasurement() async => '{}';

  @override
  void close() {}
}
