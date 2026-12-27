import 'package:drift/drift.dart';

import '../models/environmental_measurement.dart';
import 'app_database.dart';
import 'measurement_repository.dart';

class DriftMeasurementRepository implements MeasurementRepository {
  DriftMeasurementRepository(this._db);

  final AppDatabase _db;

  @override
  Future<int> ensureDevice(String mac) async {
    final normalized = mac.toUpperCase();

    final existing = await (_db.select(_db.dispositivos)
          ..where((t) => t.macAddress.equals(normalized)))
        .getSingleOrNull();
    if (existing != null) return existing.id;

    // Sin servidor todavía no existe el id oficial. Se usa un id negativo
    // temporal para no chocar con los ids del servidor; la sincronización
    // lo reemplazará al descargar el dispositivo.
    final minId = _db.dispositivos.id.min();
    final lowest = await (_db.selectOnly(_db.dispositivos)
          ..addColumns([minId]))
        .map((row) => row.read(minId))
        .getSingle();
    final id = (lowest != null && lowest < 0) ? lowest - 1 : -1;

    await _db.into(_db.dispositivos).insert(DispositivosCompanion(
          id: Value(id),
          nombre: const Value('ESP32'),
          macAddress: Value(normalized),
          actualizadoEn: Value(EnvironmentalMeasurement.toEpochSeconds(
              DateTime.now())),
        ));
    return id;
  }

  @override
  Future<bool> save(int deviceId, EnvironmentalMeasurement measurement,
      {int? seq}) {
    final seconds = EnvironmentalMeasurement.toEpochSeconds(measurement.dateTime);

    return _db.transaction<bool>(() async {
      // Misma regla que UNIQUE (dispositivo_id, fecha_hora): no se duplica.
      final exists = await (_db.select(_db.mediciones)
            ..where((t) =>
                t.dispositivoId.equals(deviceId) & t.fechaHora.equals(seconds))
            ..limit(1))
          .getSingleOrNull();
      if (exists != null) return false;

      await _db.into(_db.mediciones).insert(MedicionesCompanion(
            dispositivoId: Value(deviceId),
            temperatura: Value(measurement.temperature),
            humedadSuelo: Value(measurement.soilHumidity),
            fechaHora: Value(seconds),
            estadoSync: Value(measurement.syncStatus.code),
          ));

      if (seq != null) {
        await (_db.update(_db.dispositivos)
              ..where((t) => t.id.equals(deviceId)))
            .write(DispositivosCompanion(ultimoSeq: Value(seq)));
      }
      return true;
    });
  }

  @override
  Future<List<EnvironmentalMeasurement>> getPage(
      {int limit = 30, DateTime? before}) async {
    final query = _db.select(_db.mediciones)
      ..orderBy([
        (t) => OrderingTerm.desc(t.fechaHora),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);
    if (before != null) {
      final seconds = EnvironmentalMeasurement.toEpochSeconds(before);
      query.where((t) => t.fechaHora.isSmallerThanValue(seconds));
    }

    final rows = await query.get();
    return rows
        .map((r) => EnvironmentalMeasurement(
              id: r.id,
              temperature: r.temperatura,
              soilHumidity: r.humedadSuelo,
              dateTime: EnvironmentalMeasurement.fromEpochSeconds(r.fechaHora),
              syncStatus: SyncStatus.fromCode(r.estadoSync),
            ))
        .toList();
  }

  @override
  Future<int> count() async {
    final total = _db.mediciones.id.count();
    final row = await (_db.selectOnly(_db.mediciones)..addColumns([total]))
        .getSingle();
    return row.read(total) ?? 0;
  }
}
