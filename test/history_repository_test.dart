// Consultas del historial sobre la base real (Drift + SQLite) en memoria.
// Si falla con un error de librería "sqlite3" no encontrada, es el entorno de
// la PC y no el código: la validación definitiva es en el celular.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/local/app_database.dart';
import 'package:agrogestion/data/local/drift_history_repository.dart';
import 'package:agrogestion/data/local/drift_measurement_repository.dart';
import 'package:agrogestion/data/models/environmental_measurement.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';

void main() {
  late AppDatabase db;
  late DriftMeasurementRepository measurements;
  late DriftHistoryRepository history;
  late int deviceId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    measurements = DriftMeasurementRepository(db);
    history = DriftHistoryRepository(db);
    deviceId = await measurements.ensureDevice('AA:BB:CC:DD:EE:FF');
  });

  tearDown(() => db.close());

  Future<void> add(DateTime t, double temp, double hum) => measurements.save(
        deviceId,
        EnvironmentalMeasurement(
            temperature: temp, soilHumidity: hum, dateTime: t),
      );

  final day = DateTime(2026, 11, 10);
  DateTime at(int h, [int m = 0, int s = 0]) =>
      DateTime(2026, 11, 10, h, m, s);

  test('el filtro incluye el día final hasta las 23:59:59', () async {
    await add(at(0), 20, 50); // 00:00:00 del día elegido
    await add(at(23, 59, 59), 21, 51); // último segundo del día
    await add(DateTime(2026, 11, 11, 0, 0, 0), 22, 52); // día siguiente: fuera

    final from = DateTime(2026, 11, 10);
    final to = DateTime(2026, 11, 10, 23, 59, 59);
    final rows = await history.page(deviceId: deviceId, from: from, to: to);

    expect(rows, hasLength(2));
    expect(await history.count(deviceId: deviceId, from: from, to: to), 2);
    // de la más reciente a la más antigua
    expect(rows.first.dateTime, at(23, 59, 59));
    expect(rows.last.dateTime, at(0));
  });

  test('excluye lo anterior a la fecha inicial', () async {
    await add(DateTime(2026, 11, 9, 23, 59, 59), 10, 10);
    await add(at(8), 20, 50);
    final rows = await history.page(
        deviceId: deviceId, from: day, to: DateTime(2026, 11, 10, 23, 59, 59));
    expect(rows.map((m) => m.temperature), [20]);
  });

  test('resumen: promedio, máximo y mínimo con su hora', () async {
    await add(at(8), 20, 50);
    await add(at(12), 30, 60);
    await add(at(16), 25, 70);

    final s = await history.series(
      deviceId: deviceId,
      variable: EnvVariable.temperature,
      from: day,
      to: DateTime(2026, 11, 10, 23, 59, 59),
    );
    expect(s.stats, isNotNull);
    expect(s.stats!.average, closeTo(25, 1e-9));
    expect(s.stats!.max, 30);
    expect(s.stats!.maxAt, at(12));
    expect(s.stats!.min, 20);
    expect(s.stats!.minAt, at(8));
    expect(s.stats!.count, 3);
  });

  test('cada variable tiene su propia serie', () async {
    await add(at(9), 20, 50);
    await add(at(10), 30, 80);
    final hum = await history.series(
      deviceId: deviceId,
      variable: EnvVariable.humidity,
      from: day,
      to: DateTime(2026, 11, 10, 23, 59, 59),
    );
    expect(hum.stats!.max, 80);
    expect(hum.stats!.min, 50);
  });

  test('el gráfico no pasa de ~60 puntos aunque haya miles de registros',
      () async {
    // 600 mediciones, una por minuto
    for (var i = 0; i < 600; i++) {
      await add(DateTime(2026, 11, 10, 0, 0, 0).add(Duration(minutes: i)),
          20 + (i % 10).toDouble(), 50);
    }
    final s = await history.series(
      deviceId: deviceId,
      variable: EnvVariable.temperature,
      from: day,
      to: DateTime(2026, 11, 10, 23, 59, 59),
    );
    expect(s.points.length, lessThanOrEqualTo(61));
    expect(s.stats!.count, 600);
    expect(s.stats!.max, 29);
    expect(s.stats!.min, 20);
  });

  test('sin mediciones en el período devuelve vacío', () async {
    final s = await history.series(
      deviceId: deviceId,
      variable: EnvVariable.temperature,
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 2),
    );
    expect(s.points, isEmpty);
    expect(s.stats, isNull);
  });

  test('pagina el historial sin repetir registros', () async {
    for (var i = 0; i < 5; i++) {
      await add(at(8, i), 20 + i.toDouble(), 50);
    }
    final to = DateTime(2026, 11, 10, 23, 59, 59);
    final first = await history.page(deviceId: deviceId, from: day, to: to, limit: 2);
    final second = await history.page(
        deviceId: deviceId, from: day, to: to, limit: 2, before: first.last.dateTime);
    expect(first.map((m) => m.temperature), [24, 23]);
    expect(second.map((m) => m.temperature), [22, 21]);
  });
}
