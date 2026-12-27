// Prueba la base real (Drift + SQLite) en memoria.
// Si falla con un error de "sqlite3" / librería nativa no encontrada, es el
// entorno de la PC y no el código: la validación definitiva es en el celular.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/local/app_database.dart';
import 'package:agrogestion/data/local/drift_measurement_repository.dart';
import 'package:agrogestion/data/models/environmental_measurement.dart';

void main() {
  late AppDatabase db;
  late DriftMeasurementRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftMeasurementRepository(db);
  });

  tearDown(() => db.close());

  EnvironmentalMeasurement at(int second, {double t = 28.5, double h = 65}) =>
      EnvironmentalMeasurement(
        temperature: t,
        soilHumidity: h,
        dateTime: DateTime.utc(2026, 10, 25, 12, 0, second),
      );

  const mac = 'AA:BB:CC:DD:EE:FF';

  test('ensureDevice crea el dispositivo una sola vez (id local negativo)',
      () async {
    final a = await repo.ensureDevice(mac);
    final b = await repo.ensureDevice(mac.toLowerCase());
    expect(a, b);
    expect(a, lessThan(0));
  });

  test('guarda y consulta de la más reciente a la más antigua', () async {
    final id = await repo.ensureDevice(mac);
    for (final s in [1, 3, 2]) {
      expect(await repo.save(id, at(s)), isTrue);
    }
    final page = await repo.getPage();
    expect(page.map((m) => m.dateTime.toUtc().second), [3, 2, 1]);
    expect(page.first.temperature, 28.5);
    expect(page.first.soilHumidity, 65);
    expect(page.first.syncStatus, SyncStatus.pending);
  });

  test('no duplica la misma medición, pero sí valores repetidos', () async {
    final id = await repo.ensureDevice(mac);
    expect(await repo.save(id, at(1)), isTrue);
    expect(await repo.save(id, at(1)), isFalse); // misma fecha y hora
    expect(await repo.save(id, at(2)), isTrue); // mismos valores, otro instante
    expect(await repo.count(), 2);
  });

  test('pagina sin repetir registros', () async {
    final id = await repo.ensureDevice(mac);
    for (var s = 1; s <= 5; s++) {
      await repo.save(id, at(s));
    }
    final first = await repo.getPage(limit: 2);
    final second = await repo.getPage(limit: 2, before: first.last.dateTime);
    expect(first.map((m) => m.dateTime.toUtc().second), [5, 4]);
    expect(second.map((m) => m.dateTime.toUtc().second), [3, 2]);
  });

  test('sin registros devuelve lista vacía', () async {
    expect(await repo.getPage(), isEmpty);
    expect(await repo.count(), 0);
  });
}
