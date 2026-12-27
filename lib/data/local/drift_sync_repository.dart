import 'package:drift/drift.dart';

import '../models/environmental_measurement.dart';
import '../models/environmental_variable.dart';
import '../models/sync_models.dart';
import 'app_database.dart';
import 'sync_repository.dart';

class DriftSyncRepository implements SyncRepository {
  DriftSyncRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<LocalDevice>> devicesWithPending() async {
    final devices = await _db.select(_db.dispositivos).get();
    final result = <LocalDevice>[];
    for (final d in devices) {
      // Usa el índice parcial de pendientes: no recorre lo ya sincronizado.
      final row = await _db.customSelect(
        'SELECT 1 AS x FROM mediciones '
        'WHERE estado_sync = 0 AND dispositivo_id = ? LIMIT 1',
        variables: [Variable.withInt(d.id)],
        readsFrom: {_db.mediciones},
      ).getSingleOrNull();
      if (row != null) result.add(LocalDevice(id: d.id, mac: d.macAddress));
    }
    return result;
  }

  @override
  Future<LocalDevice?> activeDevice() async {
    final row = await (_db.select(_db.dispositivos)
          ..orderBy([(t) => OrderingTerm.desc(t.actualizadoEn)])
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : LocalDevice(id: row.id, mac: row.macAddress);
  }

  @override
  Future<int> importRemote(int deviceId, List<RemoteSample> samples) async {
    if (samples.isEmpty) return 0;

    // Temperatura y humedad del mismo segundo van en una sola medición.
    final byTime = <int, ({double? t, double? h})>{};
    for (final s in samples) {
      final current = byTime[s.epochSeconds] ?? (t: null, h: null);
      byTime[s.epochSeconds] = s.variable == EnvVariable.temperature
          ? (t: s.value, h: current.h)
          : (t: current.t, h: s.value);
    }

    var inserted = 0;
    await _db.transaction(() async {
      for (final e in byTime.entries) {
        // INSERT OR IGNORE: si ya hay una medición en ese segundo (por la
        // regla UNIQUE) se deja como está; nunca se duplica ni se pisa.
        final t = e.value.t;
        final h = e.value.h;
        inserted += await _db.customUpdate(
          'INSERT OR IGNORE INTO mediciones '
          '(dispositivo_id, temperatura, humedad_suelo, fecha_hora, estado_sync) '
          'VALUES (?, ${t == null ? 'NULL' : '?'}, ${h == null ? 'NULL' : '?'}, ?, 1)',
          variables: [
            Variable.withInt(deviceId),
            if (t != null) Variable.withReal(t),
            if (h != null) Variable.withReal(h),
            Variable.withInt(e.key),
          ],
          updates: {_db.mediciones},
        );
      }
    });
    return inserted;
  }

  @override
  Future<Map<EnvVariable, int>?> serverSensorIds(int deviceId) async {
    final rows = await (_db.select(_db.sensores)
          ..where((t) => t.dispositivoId.equals(deviceId)))
        .get();
    final ids = <EnvVariable, int>{};
    for (final r in rows) {
      final v = EnvVariable.fromCode(r.tipo);
      // Los ids negativos son temporales (aún no se conoce el del servidor).
      if (v != null && r.id > 0) ids[v] = r.id;
    }
    return ids.length == EnvVariable.values.length ? ids : null;
  }

  @override
  Future<void> saveSensorIds(int deviceId, List<RemoteSensor> sensors) {
    return _db.transaction<void>(() async {
      final now = EnvironmentalMeasurement.toEpochSeconds(DateTime.now());

      for (final s in sensors) {
        final existing = await (_db.select(_db.sensores)
              ..where((t) =>
                  t.dispositivoId.equals(deviceId) &
                  t.tipo.equals(s.variable.code)))
            .getSingleOrNull();

        if (existing == null) {
          await _db.into(_db.sensores).insert(SensoresCompanion(
                id: Value(s.id),
                dispositivoId: Value(deviceId),
                tipo: Value(s.variable.code),
                unidad: Value(s.variable.unit),
                actualizadoEn: Value(now),
              ));
        } else if (existing.id != s.id) {
          // Reemplaza el id temporal por el del servidor. Los rangos
          // configurados en el teléfono se conservan.
          final clash = await (_db.select(_db.sensores)
                ..where((t) => t.id.equals(s.id)))
              .getSingleOrNull();
          if (clash != null) {
            throw StateError('El sensor ${s.id} ya pertenece a otro dispositivo.');
          }
          await _db.customUpdate(
            'UPDATE sensores SET id = ?, actualizado_en = ? WHERE id = ?',
            variables: [
              Variable.withInt(s.id),
              Variable.withInt(now),
              Variable.withInt(existing.id),
            ],
            updates: {_db.sensores},
          );
        }
      }

      // Datos descriptivos del dispositivo (no se cambia su id local).
      final first = sensors.isEmpty ? null : sensors.first;
      if (first != null) {
        await (_db.update(_db.dispositivos)
              ..where((t) => t.id.equals(deviceId)))
            .write(DispositivosCompanion(
          nombre: first.deviceName == null
              ? const Value.absent()
              : Value(first.deviceName),
          loteId: Value(first.loteId),
          loteCodigo: Value(first.loteCodigo),
          loteNombre: Value(first.loteNombre),
        ));
      }
    });
  }

  @override
  Future<List<PendingMeasurement>> pendingBatch(int deviceId,
      {int limit = 250}) async {
    final rows = await _db.customSelect(
      'SELECT id, temperatura, humedad_suelo, fecha_hora FROM mediciones '
      'WHERE estado_sync = 0 AND dispositivo_id = ? ORDER BY id LIMIT ?',
      variables: [Variable.withInt(deviceId), Variable.withInt(limit)],
      readsFrom: {_db.mediciones},
    ).get();

    return rows
        .map((r) => PendingMeasurement(
              id: r.read<int>('id'),
              temperature: r.read<double?>('temperatura'),
              humidity: r.read<double?>('humedad_suelo'),
              epochSeconds: r.read<int>('fecha_hora'),
            ))
        .toList();
  }

  @override
  Future<void> applyResults({
    required List<int> synced,
    required Map<int, String> rejected,
  }) {
    return _db.transaction<void>(() async {
      // Solo se tocan filas que siguen pendientes.
      for (var i = 0; i < synced.length; i += 400) {
        final end = i + 400 > synced.length ? synced.length : i + 400;
        final chunk = synced.sublist(i, end);
        final marks = List.filled(chunk.length, '?').join(',');
        await _db.customUpdate(
          'UPDATE mediciones SET estado_sync = 1, motivo_rechazo = NULL '
          'WHERE estado_sync = 0 AND id IN ($marks)',
          variables: [for (final id in chunk) Variable.withInt(id)],
          updates: {_db.mediciones},
        );
      }
      for (final e in rejected.entries) {
        await _db.customUpdate(
          'UPDATE mediciones SET estado_sync = 2, motivo_rechazo = ? '
          'WHERE estado_sync = 0 AND id = ?',
          variables: [Variable.withString(e.value), Variable.withInt(e.key)],
          updates: {_db.mediciones},
        );
      }
    });
  }

  @override
  Future<int> pendingCount() async {
    final row = await _db.customSelect(
      'SELECT COUNT(*) AS n FROM mediciones WHERE estado_sync = 0',
      readsFrom: {_db.mediciones},
    ).getSingle();
    return row.read<int>('n');
  }

  @override
  Future<SyncCounts> counts() async {
    final rows = await _db.customSelect(
      'SELECT estado_sync AS s, COUNT(*) AS n FROM mediciones GROUP BY estado_sync',
      readsFrom: {_db.mediciones},
    ).get();
    var pending = 0, synced = 0, rejected = 0;
    for (final r in rows) {
      final n = r.read<int>('n');
      switch (r.read<int>('s')) {
        case 0:
          pending = n;
        case 1:
          synced = n;
        case 2:
          rejected = n;
      }
    }
    return SyncCounts(pending: pending, synced: synced, rejected: rejected);
  }

  @override
  Future<List<RejectedInfo>> recentRejected({int limit = 5}) async {
    final rows = await _db.customSelect(
      'SELECT fecha_hora, motivo_rechazo FROM mediciones '
      'WHERE estado_sync = 2 ORDER BY id DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
      readsFrom: {_db.mediciones},
    ).get();
    return rows
        .map((r) => RejectedInfo(
              dateTime: EnvironmentalMeasurement.fromEpochSeconds(
                  r.read<int>('fecha_hora')),
              reason: r.read<String?>('motivo_rechazo'),
            ))
        .toList();
  }
}
