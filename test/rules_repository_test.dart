// Rangos y alertas sobre la base real (Drift + SQLite) en memoria.
// Si falla con un error de librería "sqlite3" no encontrada, es el entorno de
// la PC y no el código: la validación definitiva es en el celular.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/local/app_database.dart';
import 'package:agrogestion/data/local/drift_alert_repository.dart';
import 'package:agrogestion/data/local/drift_measurement_repository.dart';
import 'package:agrogestion/data/local/drift_threshold_repository.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';
import 'package:agrogestion/data/models/threshold.dart';

void main() {
  late AppDatabase db;
  late DriftThresholdRepository thresholds;
  late DriftAlertRepository alerts;
  late int deviceId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    thresholds = DriftThresholdRepository(db);
    alerts = DriftAlertRepository(db);
    deviceId =
        await DriftMeasurementRepository(db).ensureDevice('AA:BB:CC:DD:EE:FF');
  });

  tearDown(() => db.close());

  Future<void> create(EnvVariable v, Anomaly a, {double value = 35}) =>
      alerts.create(
        deviceId: deviceId,
        variable: v,
        anomaly: a,
        value: value,
        limit: 30,
        at: DateTime.now(),
      );

  group('Rangos', () {
    test('sin configurar devuelve las dos variables vacías', () async {
      final all = await thresholds.getAll(deviceId);
      expect(all.keys, EnvVariable.values);
      expect(all.values.every((t) => !t.isConfigured), isTrue);
    });

    test('guarda, actualiza y marca como pendiente de sincronizar', () async {
      await thresholds.save(deviceId,
          const Threshold(variable: EnvVariable.temperature, min: 18, max: 30));
      await thresholds.save(deviceId,
          const Threshold(variable: EnvVariable.temperature, min: 20, max: 32));
      await thresholds.save(deviceId,
          const Threshold(variable: EnvVariable.humidity, min: 45, max: 80));

      final all = await thresholds.getAll(deviceId);
      expect(all[EnvVariable.temperature]!.min, 20);
      expect(all[EnvVariable.temperature]!.max, 32);
      expect(all[EnvVariable.temperature]!.pending, isTrue);
      expect(all[EnvVariable.humidity]!.max, 80);
    });

    test('CP19: saveAll es atómico: si uno falla no se guarda ninguno', () async {
      await thresholds.saveAll(deviceId, const [
        Threshold(variable: EnvVariable.temperature, min: 18, max: 30),
        Threshold(variable: EnvVariable.humidity, min: 45, max: 80),
      ]);

      // El segundo rango viola la regla mínimo < máximo de la base de datos.
      await expectLater(
        thresholds.saveAll(deviceId, const [
          Threshold(variable: EnvVariable.temperature, min: 5, max: 10),
          Threshold(variable: EnvVariable.humidity, min: 90, max: 20),
        ]),
        throwsA(anything),
      );

      final all = await thresholds.getAll(deviceId);
      expect(all[EnvVariable.temperature]!.min, 18); // conserva lo anterior
      expect(all[EnvVariable.temperature]!.max, 30);
      expect(all[EnvVariable.humidity]!.max, 80);
    });

    test('activeDeviceId devuelve el dispositivo registrado', () async {
      expect(await thresholds.activeDeviceId(), deviceId);
    });
  });

  group('Alertas', () {
    test('se guardan y se listan de la más reciente a la más antigua',
        () async {
      await create(EnvVariable.temperature, Anomaly.high);
      await create(EnvVariable.humidity, Anomaly.low, value: 12);
      final page = await alerts.getPage();
      expect(page, hasLength(2));
      expect(page.first.variable, EnvVariable.humidity);
      expect(page.first.value, 12);
      expect(page.first.isActive, isTrue);
    });

    test('la base impide dos alertas vigentes de la misma variable',
        () async {
      await create(EnvVariable.temperature, Anomaly.high);
      await expectLater(
          create(EnvVariable.temperature, Anomaly.high), throwsA(anything));
      expect(await alerts.getPage(), hasLength(1));
    });

    test('tras resolverla se puede crear una nueva', () async {
      await create(EnvVariable.temperature, Anomaly.high);
      final open = await alerts.openAlerts(deviceId);
      expect(open, hasLength(1));
      await alerts.resolve(open.first.id, DateTime.now());
      expect(await alerts.openAlerts(deviceId), isEmpty);
      await create(EnvVariable.temperature, Anomaly.low, value: 10);
      expect(await alerts.getPage(), hasLength(2));
    });

    test('cuenta y marca como leídas', () async {
      await create(EnvVariable.temperature, Anomaly.high);
      await create(EnvVariable.humidity, Anomaly.low);
      expect(await alerts.unreadCount(), 2);
      await alerts.markAllRead();
      expect(await alerts.unreadCount(), 0);
    });

    test('pagina sin repetir alertas', () async {
      for (var i = 0; i < 3; i++) {
        await create(EnvVariable.temperature, Anomaly.high);
        final open = await alerts.openAlerts(deviceId);
        await alerts.resolve(open.first.id, DateTime.now());
      }
      final first = await alerts.getPage(limit: 2);
      final second = await alerts.getPage(limit: 2, beforeId: first.last.id);
      expect(first, hasLength(2));
      expect(second, hasLength(1));
      expect(second.first.id, lessThan(first.last.id));
    });
  });
}
