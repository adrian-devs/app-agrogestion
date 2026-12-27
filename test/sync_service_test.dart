// Sincronización con repositorio, servidor y conexión simulados (sin red).
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/local/sync_repository.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';
import 'package:agrogestion/data/models/sync_models.dart';
import 'package:agrogestion/data/remote/auth_service.dart';
import 'package:agrogestion/data/remote/http_gateway.dart';
import 'package:agrogestion/data/remote/monitoring_api.dart';
import 'package:agrogestion/logic/sync_service.dart';

class Row0 {
  Row0(this.id, this.t, this.h, this.secs);
  final int id;
  final double? t;
  final double? h;
  final int secs;
  int state = 0;
  String? reason;
}

class FakeRepo implements SyncRepository {
  final List<Row0> rows = [];
  Map<EnvVariable, int>? ids;
  final List<RemoteSample> imported = [];
  final Set<int> existingEpochs = {};

  @override
  Future<LocalDevice?> activeDevice() async =>
      const LocalDevice(id: -1, mac: 'AA:BB:CC:DD:EE:FF');

  @override
  Future<int> importRemote(int deviceId, List<RemoteSample> samples) async {
    imported.addAll(samples);
    final epochs = samples.map((x) => x.epochSeconds).toSet();
    return epochs.difference(existingEpochs).length;
  }

  @override
  Future<List<LocalDevice>> devicesWithPending() async => rows.any((r) => r.state == 0)
      ? [const LocalDevice(id: -1, mac: 'AA:BB:CC:DD:EE:FF')]
      : [];

  @override
  Future<Map<EnvVariable, int>?> serverSensorIds(int deviceId) async => ids;

  @override
  Future<void> saveSensorIds(int deviceId, List<RemoteSensor> sensors) async {
    ids = {for (final s in sensors) s.variable: s.id};
  }

  @override
  Future<List<PendingMeasurement>> pendingBatch(int deviceId, {int limit = 250}) async =>
      rows
          .where((r) => r.state == 0)
          .take(limit)
          .map((r) => PendingMeasurement(
              id: r.id, temperature: r.t, humidity: r.h, epochSeconds: r.secs))
          .toList();

  @override
  Future<void> applyResults(
      {required List<int> synced, required Map<int, String> rejected}) async {
    for (final r in rows) {
      if (r.state != 0) continue;
      if (synced.contains(r.id)) r.state = 1;
      if (rejected.containsKey(r.id)) {
        r.state = 2;
        r.reason = rejected[r.id];
      }
    }
  }

  @override
  Future<int> pendingCount() async => rows.where((r) => r.state == 0).length;

  @override
  Future<SyncCounts> counts() async => SyncCounts(
        pending: rows.where((r) => r.state == 0).length,
        synced: rows.where((r) => r.state == 1).length,
        rejected: rows.where((r) => r.state == 2).length,
      );

  @override
  Future<List<RejectedInfo>> recentRejected({int limit = 5}) async => [];
}

class FakeApi implements RemoteApi {
  final List<List<SyncItem>> sent = [];
  List<RemoteSensor> sensors = const [
    RemoteSensor(id: 11, variable: EnvVariable.temperature, mac: 'AA:BB:CC:DD:EE:FF'),
    RemoteSensor(id: 12, variable: EnvVariable.humidity, mac: 'AA:BB:CC:DD:EE:FF'),
  ];
  int sensorCalls = 0;
  final List<({int sensorId, int page})> readingCalls = [];
  Future<RemotePage> Function(int sensorId, int page)? onReadings;

  @override
  Future<RemotePage> readings({
    required int sensorId,
    required DateTime from,
    required DateTime to,
    int page = 1,
    int limit = 1000,
  }) async {
    readingCalls.add((sensorId: sensorId, page: page));
    if (onReadings != null) return onReadings!(sensorId, page);
    return const RemotePage(total: 0, page: 1, pages: 1, items: []);
  }
  Future<List<RemoteResult>> Function(List<SyncItem> items, int call)? onSync;

  @override
  Future<List<RemoteSensor>> sensorsByMac(String mac) async {
    sensorCalls++;
    return sensors;
  }

  @override
  Future<List<RemoteResult>> syncReadings(List<SyncItem> items) async {
    sent.add(items);
    if (onSync != null) return onSync!(items, sent.length);
    return [
      for (var i = 0; i < items.length; i++)
        RemoteResult(index: i, state: RemoteState.accepted)
    ];
  }
}

class FakeAuth implements AuthGate {
  bool session = true;
  @override
  Future<bool> hasSession() async => session;
  @override
  Future<String?> validAccessToken({bool forceRefresh = false}) async => 'a.b.c';
}

class FakeProbe implements InternetProbe {
  bool internet = true;
  @override
  Future<bool> hasInternet() async => internet;
}

void main() {
  late FakeRepo repo;
  late FakeApi api;
  late FakeAuth auth;
  late FakeProbe probe;
  late List<Duration> delays;
  late SyncService service;

  final now = DateTime.utc(2026, 11, 20, 12);
  final base = DateTime.utc(2026, 11, 19).millisecondsSinceEpoch ~/ 1000;

  void seed(int n) {
    for (var i = 0; i < n; i++) {
      repo.rows.add(Row0(i + 1, 25.0 + (i % 5), 60.0, base + i * 60));
    }
  }

  setUp(() {
    repo = FakeRepo();
    api = FakeApi();
    auth = FakeAuth();
    probe = FakeProbe();
    delays = [];
    service = SyncService(
      repo: repo,
      api: api,
      auth: auth,
      probe: probe,
      configCheck: () => null,
      delay: (d) async => delays.add(d),
      clock: () => now,
    );
  });

  tearDown(() => service.dispose());

  test('Prueba 1: sin internet no se envía nada y todo queda pendiente', () async {
    seed(10);
    probe.internet = false;
    await service.syncNow();
    expect(api.sent, isEmpty);
    expect(repo.rows.every((r) => r.state == 0), isTrue);
    expect(service.lastOk, isFalse);
  });

  test('Prueba 2: con internet se sincroniza y no se borra ningún registro',
      () async {
    seed(10);
    await service.syncNow();
    expect(repo.rows, hasLength(10)); // se conservan
    expect(repo.rows.every((r) => r.state == 1), isTrue);
    expect(api.sent.single, hasLength(20)); // 10 mediciones x 2 variables
    expect(service.lastOk, isTrue);
  });

  test('Prueba 3: lo ya sincronizado no se vuelve a enviar', () async {
    seed(10);
    await service.syncNow();
    await service.syncNow();
    expect(api.sent, hasLength(1));
  });

  test('una lectura duplicada en el servidor cuenta como sincronizada', () async {
    seed(3);
    api.onSync = (items, _) async => [
          for (var i = 0; i < items.length; i++)
            RemoteResult(index: i, state: RemoteState.duplicate)
        ];
    await service.syncNow();
    expect(repo.rows.every((r) => r.state == 1), isTrue);
  });

  test('una medición rechazada se marca con su motivo y no se reintenta',
      () async {
    seed(3);
    api.onSync = (items, _) async => [
          RemoteResult(
              index: 0, state: RemoteState.rejected, reason: 'Sensor inválido'),
          for (var i = 1; i < items.length; i++)
            RemoteResult(index: i, state: RemoteState.accepted)
        ];
    await service.syncNow();
    expect(repo.rows[0].state, 2);
    expect(repo.rows[0].reason, 'Sensor inválido');
    expect(repo.rows[1].state, 1);
    await service.syncNow();
    expect(api.sent, hasLength(1)); // la rechazada no se vuelve a enviar
  });

  test('Prueba 4: un corte de red a mitad de envío no pierde nada', () async {
    seed(600); // 3 tandas: 250 + 250 + 100
    api.onSync = (items, call) async {
      if (call == 2) throw const NetworkUnavailable();
      return [
        for (var i = 0; i < items.length; i++)
          RemoteResult(index: i, state: RemoteState.accepted)
      ];
    };
    await service.syncNow();
    expect(repo.rows.where((r) => r.state == 1), hasLength(250));
    expect(repo.rows.where((r) => r.state == 0), hasLength(350));
    expect(repo.rows, hasLength(600));

    api.onSync = null; // vuelve la conexión
    api.sent.clear();
    await service.syncNow();
    expect(repo.rows.every((r) => r.state == 1), isTrue);
    expect(api.sent.fold<int>(0, (n, b) => n + b.length), 700); // solo las 350 pendientes
  });

  test('las tandas nunca pasan de 500 lecturas y se espacian', () async {
    seed(600);
    await service.syncNow();
    expect(api.sent, hasLength(3));
    expect(api.sent.every((b) => b.length <= 500), isTrue);
    expect(delays.length, 2); // pausa entre tandas
  });

  test('ante un 429 espera lo indicado y reintenta', () async {
    seed(5);
    api.onSync = (items, call) async {
      if (call == 1) throw const ApiException(429, 'Demasiadas solicitudes', retryAfterSeconds: 7);
      return [
        for (var i = 0; i < items.length; i++)
          RemoteResult(index: i, state: RemoteState.accepted)
      ];
    };
    await service.syncNow();
    expect(delays, contains(const Duration(seconds: 7)));
    expect(repo.rows.every((r) => r.state == 1), isTrue);
  });

  test('si la sesión venció, nada se pierde y se pide iniciar sesión', () async {
    seed(5);
    api.onSync = (items, call) async => throw const SessionExpiredException();
    await service.syncNow();
    expect(repo.rows.every((r) => r.state == 0), isTrue);
    expect(service.loggedIn, isFalse);
  });

  test('un error 500 deja las mediciones pendientes', () async {
    seed(5);
    api.onSync = (items, call) async =>
        throw const ApiException(500, 'Error del servidor', requestId: 'abc');
    await service.syncNow();
    expect(repo.rows.every((r) => r.state == 0), isTrue);
    expect(service.message, contains('abc'));
  });

  test('sin sesión iniciada no se envía nada', () async {
    seed(5);
    auth.session = false;
    await service.syncNow();
    expect(api.sent, isEmpty);
    expect(repo.rows.every((r) => r.state == 0), isTrue);
  });

  test('si el servidor no tiene ambos sensores no se envía nada', () async {
    seed(5);
    api.sensors = const [
      RemoteSensor(id: 11, variable: EnvVariable.temperature, mac: 'AA:BB:CC:DD:EE:FF'),
    ];
    await service.syncNow();
    expect(api.sent, isEmpty);
    expect(service.message, contains('sensores'));
    expect(repo.rows.every((r) => r.state == 0), isTrue);
  });

  test('los ids de sensores se piden una sola vez', () async {
    seed(3);
    await service.syncNow();
    repo.rows.add(Row0(99, 25, 60, base + 99999));
    await service.syncNow();
    expect(api.sensorCalls, 1);
  });

  test('no se envían valores vacíos ni fechas inválidas', () async {
    repo.rows.addAll([
      Row0(1, 25, null, base), // solo temperatura
      Row0(2, 25, 60, DateTime.utc(2024, 1, 1).millisecondsSinceEpoch ~/ 1000), // fecha inválida
    ]);
    await service.syncNow();
    expect(api.sent.single, hasLength(1)); // solo la temperatura de la primera
    expect(api.sent.single.single.sensorId, 11);
    expect(repo.rows[0].state, 1);
    expect(repo.rows[1].state, 2);
  });

  test('Prueba 5: dos sincronizaciones a la vez se ejecutan una sola vez',
      () async {
    seed(10);
    final a = service.syncNow();
    final b = service.syncNow();
    await Future.wait([a, b]);
    expect(api.sent, hasLength(1));
  });

  group('Descargar del servidor (historial)', () {
    final from = DateTime.utc(2026, 11, 1);
    final to = DateTime.utc(2026, 11, 20);
    RemoteReading r(double v, int secs) => RemoteReading(
        value: v, at: DateTime.fromMillisecondsSinceEpoch(secs * 1000, isUtc: true));

    test('guarda lo que solo estaba en el servidor, emparejando por segundo',
        () async {
      api.onReadings = (sensorId, page) async => RemotePage(
            total: 2,
            page: 1,
            pages: 1,
            items: sensorId == 11
                ? [r(30, 1000), r(31, 2000)] // temperatura
                : [r(60, 1000)], // humedad
          );
      final result = await service.pullHistory(from: from, to: to);
      expect(result.status, PullStatus.done);
      expect(result.inserted, 2); // dos instantes distintos
      expect(repo.imported, hasLength(3));
      expect(api.readingCalls.map((c) => c.sensorId).toSet(), {11, 12});
    });

    test('sin internet no consulta nada y lo avisa', () async {
      probe.internet = false;
      final result = await service.pullHistory(from: from, to: to);
      expect(result.status, PullStatus.offline);
      expect(api.readingCalls, isEmpty);
      expect(api.sensorCalls, 0);
    });

    test('un error del servidor no rompe nada y se informa', () async {
      api.onReadings = (sensorId, page) async =>
          throw const ApiException(503, 'El servidor no está disponible.');
      final result = await service.pullHistory(from: from, to: to);
      expect(result.status, PullStatus.failed);
      expect(result.message, contains('servidor'));
      expect(repo.imported, isEmpty);
    });

    test('un corte de red se informa sin perder lo del teléfono', () async {
      api.onReadings = (sensorId, page) async => throw const NetworkUnavailable('sin ruta');
      final result = await service.pullHistory(from: from, to: to);
      expect(result.status, PullStatus.failed);
      expect(result.message, 'sin ruta');
    });

    test('descarta valores imposibles (datos corruptos)', () async {
      api.onReadings = (sensorId, page) async => RemotePage(
            total: 1,
            page: 1,
            pages: 1,
            items: sensorId == 11 ? [r(500, 1000)] : [r(-5, 1000)],
          );
      final result = await service.pullHistory(from: from, to: to);
      expect(result.inserted, 0);
      expect(repo.imported, isEmpty);
    });

    test('si el período tiene demasiadas lecturas descarga un máximo y avisa',
        () async {
      api.onReadings = (sensorId, page) async =>
          RemotePage(total: 99999, page: page, pages: 99, items: [r(25, 1000 + page)]);
      final result = await service.pullHistory(from: from, to: to);
      expect(result.truncated, isTrue);
      expect(api.readingCalls, hasLength(SyncService.pullMaxPages * 2));
      expect(delays.length, SyncService.pullMaxPages * 2 - 1); // espaciadas
    });

    test('no descarga mientras se está enviando (evita saturar al servidor)',
        () async {
      seed(3);
      final pushing = service.syncNow();
      final result = await service.pullHistory(from: from, to: to);
      await pushing;
      expect(result.status, PullStatus.skipped);
    });

    test('si la sesión terminó avisa para volver al login', () async {
      var expired = false;
      final s2 = SyncService(
        repo: repo,
        api: api,
        auth: auth,
        probe: probe,
        configCheck: () => null,
        delay: (d) async {},
        clock: () => now,
        onSessionExpired: () => expired = true,
      );
      api.onReadings = (sensorId, page) async => throw const SessionExpiredException();
      final result = await s2.pullHistory(from: from, to: to);
      expect(result.status, PullStatus.failed);
      expect(expired, isTrue);
      s2.dispose();
    });
  });

  group('Reintentos automáticos progresivos', () {
    int minutesToNext() => service.nextAutoAt!.difference(now).inMinutes;

    test('si falla con internet, la espera crece: 5, 10, 20 y 30 minutos', () async {
      seed(3);
      api.onSync = (items, call) async =>
          throw const ApiException(500, 'Error del servidor');
      final waits = <int>[];
      for (var i = 0; i < 5; i++) {
        await service.syncNow();
        waits.add(minutesToNext());
      }
      expect(waits, [5, 10, 20, 30, 30]);
    });

    test('un envío correcto reinicia la espera (2 minutos)', () async {
      seed(3);
      var fail = true;
      api.onSync = (items, call) async {
        if (fail) throw const ApiException(500, 'Error del servidor');
        return [
          for (var i = 0; i < items.length; i++)
            RemoteResult(index: i, state: RemoteState.accepted)
        ];
      };
      await service.syncNow();
      await service.syncNow();
      expect(minutesToNext(), 10);
      fail = false;
      await service.syncNow();
      expect(minutesToNext(), 2);
    });

    test('sin internet no hay espera: reintenta en cuanto vuelva la conexión',
        () async {
      seed(3);
      probe.internet = false;
      await service.syncNow();
      expect(service.nextAutoAt, isNull);
    });
  });
}
