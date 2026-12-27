// Lógica de rangos y alertas, sin base de datos (repositorios en memoria).
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/local/alert_repository.dart';
import 'package:agrogestion/data/local/threshold_repository.dart';
import 'package:agrogestion/data/models/environmental_alert.dart';
import 'package:agrogestion/data/models/environmental_measurement.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';
import 'package:agrogestion/data/models/threshold.dart';
import 'package:agrogestion/logic/alert_service.dart';

class FakeThresholds implements ThresholdRepository {
  final Map<EnvVariable, Threshold> data = {};

  @override
  Future<int?> activeDeviceId() async => 1;

  @override
  Future<Map<EnvVariable, Threshold>> getAll(int deviceId) async => {
        for (final v in EnvVariable.values) v: data[v] ?? Threshold.empty(v),
      };

  @override
  Future<void> save(int deviceId, Threshold t) async => data[t.variable] = t;

  /// Si se indica, el guardado falla (simula un error de almacenamiento).
  Object? failWith;
  int saveAllCalls = 0;

  @override
  Future<void> saveAll(int deviceId, List<Threshold> list) async {
    saveAllCalls++;
    if (failWith != null) throw failWith!;
    // atómico: todo o nada
    for (final t in list) {
      data[t.variable] = t;
    }
  }
}

class FakeAlerts implements AlertRepository {
  final List<EnvironmentalAlert> all = [];
  int _next = 1;

  @override
  Future<List<EnvironmentalAlert>> openAlerts(int deviceId) async =>
      all.where((a) => a.isActive).toList();

  @override
  Future<EnvironmentalAlert> create({
    required int deviceId,
    required EnvVariable variable,
    required Anomaly anomaly,
    required double value,
    required double limit,
    required DateTime at,
  }) async {
    final a = EnvironmentalAlert(
      id: _next++,
      variable: variable,
      anomaly: anomaly,
      value: value,
      limit: limit,
      detectedAt: at,
    );
    all.add(a);
    return a;
  }

  @override
  Future<void> resolve(int alertId, DateTime at) async {
    final i = all.indexWhere((a) => a.id == alertId);
    all[i] = all[i].copyWith(resolvedAt: at);
  }

  @override
  Future<List<EnvironmentalAlert>> getPage(
          {int limit = 30, int? beforeId}) async =>
      all.reversed.take(limit).toList();

  @override
  Future<int> unreadCount() async => all.where((a) => !a.read).length;

  @override
  Future<void> markAllRead() async {}
}

void main() {
  late FakeThresholds th;
  var canEdit = true;
  late FakeAlerts al;
  late AlertService service;

  Future<AlertService> newService() async {
    final s = AlertService(
        thresholds: th, alerts: al, canEditThresholds: () => canEdit);
    await s.attachDevice(1);
    return s;
  }

  Future<void> feed(double t, double h, [AlertService? s]) async {
    final target = s ?? service;
    target.evaluate(EnvironmentalMeasurement(
        temperature: t, soilHumidity: h, dateTime: DateTime.now()));
    await target.whenIdle();
  }

  setUp(() async {
    canEdit = true;
    th = FakeThresholds();
    al = FakeAlerts();
    service = await newService();
    await service.saveThreshold(EnvVariable.temperature, min: 18, max: 30);
    await service.saveThreshold(EnvVariable.humidity, min: 45, max: 80);
  });

  group('Comparación con los rangos', () {
    test('1. dentro del rango no genera alerta', () async {
      await feed(25, 60);
      expect(al.all, isEmpty);
    });

    test('2. inferior al mínimo genera alerta', () async {
      await feed(10, 60);
      expect(al.all, hasLength(1));
      expect(al.all.first.variable, EnvVariable.temperature);
      expect(al.all.first.anomaly, Anomaly.low);
      expect(al.all.first.value, 10);
      expect(al.all.first.limit, 18);
    });

    test('3. superior al máximo genera alerta', () async {
      await feed(35, 60);
      expect(al.all, hasLength(1));
      expect(al.all.first.anomaly, Anomaly.high);
      expect(al.all.first.limit, 30);
    });

    test('4. los límites exactos se consideran normales', () async {
      await feed(18, 45);
      await feed(30, 80);
      expect(al.all, isEmpty);
    });

    test('las dos variables se evalúan por separado', () async {
      await feed(35, 20);
      expect(al.all, hasLength(2));
      expect(al.all.map((a) => a.variable).toSet(), EnvVariable.values.toSet());
    });
  });

  group('Control de alertas repetidas', () {
    test('7. una anomalía persistente genera UNA sola alerta', () async {
      for (var i = 0; i < 200; i++) {
        service.evaluate(EnvironmentalMeasurement(
            temperature: 35, soilHumidity: 60, dateTime: DateTime.now()));
      }
      await service.whenIdle();
      expect(al.all, hasLength(1));
      expect(service.unreadCount, 1);
    });

    test('8. tras normalizarse, una nueva anomalía genera otra alerta',
        () async {
      await feed(35, 60);
      await feed(25, 60); // vuelve al rango
      expect(al.all.first.isActive, isFalse);
      await feed(36, 60); // nueva anomalía
      expect(al.all, hasLength(2));
      expect(al.all[0].isActive, isFalse);
      expect(al.all[1].isActive, isTrue);
    });

    test('cambiar de inferior a superior es una condición distinta', () async {
      await feed(10, 60);
      await feed(40, 60);
      expect(al.all, hasLength(2));
      expect(al.all[0].anomaly, Anomaly.low);
      expect(al.all[0].isActive, isFalse);
      expect(al.all[1].anomaly, Anomaly.high);
      expect(al.all[1].isActive, isTrue);
    });

    test('al reiniciar la app la alerta vigente no se duplica', () async {
      await feed(35, 60);
      final restarted = await newService(); // simula cerrar y abrir la app
      await restarted.saveThreshold(EnvVariable.temperature, min: 18, max: 30);
      await feed(35, 60, restarted);
      expect(al.all, hasLength(1));
      await feed(25, 60, restarted);
      expect(al.all.first.isActive, isFalse);
    });
  });

  group('Configuración de rangos', () {
    test('sin rangos configurados no hay alertas', () async {
      th = FakeThresholds();
      al = FakeAlerts();
      final empty = await newService();
      await feed(100, 100, empty);
      expect(al.all, isEmpty);
    });

    test('al guardar un rango se reevalúa la última medición', () async {
      th = FakeThresholds();
      al = FakeAlerts();
      final s = await newService();
      await feed(35, 60, s);
      expect(al.all, isEmpty);
      await s.saveThreshold(EnvVariable.temperature, min: 18, max: 30);
      await s.whenIdle();
      expect(al.all, hasLength(1));
    });

    test('valida los datos ingresados', () async {
      expect(await service.saveThreshold(EnvVariable.temperature, min: 30, max: 30),
          isNotNull); // mínimo igual al máximo
      expect(await service.saveThreshold(EnvVariable.temperature, min: 40, max: 20),
          isNotNull); // mínimo mayor que el máximo
      expect(await service.saveThreshold(EnvVariable.temperature, min: 20),
          isNotNull); // falta el máximo
      expect(await service.saveThreshold(EnvVariable.humidity, min: 10, max: 120),
          isNotNull); // fuera del rango físico
      expect(await service.saveThreshold(EnvVariable.humidity), isNotNull); // vacío
      expect(
          await service.saveThreshold(EnvVariable.temperature,
              min: double.nan, max: 30),
          isNotNull); // NaN
      expect(
          await service.saveThreshold(EnvVariable.temperature,
              min: 10, max: double.infinity),
          isNotNull); // Infinity
    });
  });

  group('Seguridad de la configuración de rangos', () {
    test('CP11: sin permiso no se puede modificar (aunque se llame al servicio)',
        () async {
      canEdit = false;
      final error = await service.saveThreshold(EnvVariable.temperature, min: 10, max: 20);
      expect(error, contains('permiso'));
      expect(th.data[EnvVariable.temperature]!.max, 30); // sin cambios
    });

    test('el permiso se comprueba en cada guardado (no solo al crear el servicio)',
        () async {
      expect(await service.saveThreshold(EnvVariable.temperature, min: 10, max: 20), isNull);
      canEdit = false; // por ejemplo, cambia el rol
      expect(await service.saveThreshold(EnvVariable.temperature, min: 1, max: 2), isNotNull);
      expect(th.data[EnvVariable.temperature]!.max, 20);
    });

    test('si un rango es inválido no se guarda NINGUNO (sin guardados a medias)',
        () async {
      final before = th.saveAllCalls;
      final error = await service.saveThresholds({
        EnvVariable.temperature: (min: 10.0, max: 20.0), // válido
        EnvVariable.humidity: (min: 80.0, max: 40.0), // invertido
      });
      expect(error, isNotNull);
      expect(th.saveAllCalls, before); // ni siquiera se intentó guardar
      expect(th.data[EnvVariable.temperature]!.max, 30); // conserva lo anterior
    });

    test('CP19: si falla el almacenamiento se conserva la configuración anterior',
        () async {
      th.failWith = StateError('disco lleno');
      final error = await service.saveThresholds({
        EnvVariable.temperature: (min: 10.0, max: 20.0),
        EnvVariable.humidity: (min: 30.0, max: 60.0),
      });
      expect(error, contains('configuración anterior'));
      expect(error, isNot(contains('disco'))); // sin detalles internos
      expect(th.data[EnvVariable.temperature]!.max, 30);
      expect(service.thresholds[EnvVariable.temperature]!.max, 30); // memoria intacta
    });

    test('CP18: pulsaciones seguidas no guardan dos veces', () async {
      final a = service.saveThreshold(EnvVariable.temperature, min: 10, max: 20);
      final b = service.saveThreshold(EnvVariable.temperature, min: 10, max: 20);
      final results = await Future.wait([a, b]);
      expect(results.where((e) => e == null), hasLength(1));
      expect(results.whereType<String>().single, contains('guardando'));
    });

    test('un cero escrito explícitamente es válido', () async {
      expect(await service.saveThreshold(EnvVariable.humidity, min: 0, max: 60), isNull);
      expect(service.thresholds[EnvVariable.humidity]!.min, 0);
    });

    test('un servicio sin indicar permisos no deja modificar nada', () async {
      final locked = AlertService(thresholds: th, alerts: al);
      await locked.attachDevice(1);
      expect(await locked.saveThreshold(EnvVariable.temperature, min: 1, max: 2), isNotNull);
    });
  });
}
