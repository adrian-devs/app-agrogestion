import 'package:drift/drift.dart';

import '../models/environmental_measurement.dart';
import '../models/environmental_variable.dart';
import '../models/threshold.dart';
import 'app_database.dart';
import 'threshold_repository.dart';

class DriftThresholdRepository implements ThresholdRepository {
  DriftThresholdRepository(this._db);

  final AppDatabase _db;

  @override
  Future<int?> activeDeviceId() async {
    final row = await (_db.select(_db.dispositivos)
          ..orderBy([(t) => OrderingTerm.desc(t.actualizadoEn)])
          ..limit(1))
        .getSingleOrNull();
    return row?.id;
  }

  @override
  Future<Map<EnvVariable, Threshold>> getAll(int deviceId) async {
    final rows = await (_db.select(_db.sensores)
          ..where((t) => t.dispositivoId.equals(deviceId)))
        .get();

    final result = {
      for (final v in EnvVariable.values) v: Threshold.empty(v),
    };
    for (final r in rows) {
      final variable = EnvVariable.fromCode(r.tipo);
      if (variable == null) continue;
      result[variable] = Threshold(
        variable: variable,
        min: r.umbralMin,
        max: r.umbralMax,
        pending: r.umbralesPendientes == 1,
      );
    }
    return result;
  }

  @override
  Future<void> save(int deviceId, Threshold threshold) =>
      saveAll(deviceId, [threshold]);

  @override
  Future<void> saveAll(int deviceId, List<Threshold> thresholds) {
    return _db.transaction<void>(() async {
      for (final t in thresholds) {
        await _saveOne(deviceId, t);
      }
    });
  }

  // Debe llamarse dentro de una transacción.
  Future<void> _saveOne(int deviceId, Threshold threshold) async {
    final now = EnvironmentalMeasurement.toEpochSeconds(DateTime.now());
    final existing = await (_db.select(_db.sensores)
          ..where((s) =>
              s.dispositivoId.equals(deviceId) &
              s.tipo.equals(threshold.variable.code)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.sensores)..where((s) => s.id.equals(existing.id)))
          .write(SensoresCompanion(
        umbralMin: Value(threshold.min),
        umbralMax: Value(threshold.max),
        umbralesPendientes: const Value(1),
        actualizadoEn: Value(now),
      ));
      return;
    }

    // Aún no hay id del servidor: id local negativo (igual que el
    // dispositivo); la sincronización lo reemplazará.
    final minId = _db.sensores.id.min();
    final lowest = await (_db.selectOnly(_db.sensores)..addColumns([minId]))
        .map((row) => row.read(minId))
        .getSingle();
    final id = (lowest != null && lowest < 0) ? lowest - 1 : -1;

    await _db.into(_db.sensores).insert(SensoresCompanion(
          id: Value(id),
          dispositivoId: Value(deviceId),
          tipo: Value(threshold.variable.code),
          unidad: Value(threshold.variable.unit),
          umbralMin: Value(threshold.min),
          umbralMax: Value(threshold.max),
          umbralesPendientes: const Value(1),
          actualizadoEn: Value(now),
        ));
  }
}
