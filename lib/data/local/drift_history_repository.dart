import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../models/environmental_measurement.dart';
import '../models/environmental_variable.dart';
import '../models/history_models.dart';
import 'app_database.dart';
import 'history_repository.dart';

class DriftHistoryRepository implements HistoryRepository {
  DriftHistoryRepository(this._db);

  final AppDatabase _db;

  static int _secs(DateTime t) => EnvironmentalMeasurement.toEpochSeconds(t);
  static DateTime _date(int s) => EnvironmentalMeasurement.fromEpochSeconds(s);

  // Nombre de la columna SQL (viene de un enum, nunca de texto del usuario).
  static String _column(EnvVariable v) => switch (v) {
        EnvVariable.temperature => 'temperatura',
        EnvVariable.humidity => 'humedad_suelo',
      };

  @override
  Future<int?> activeDeviceId() async {
    final row = await (_db.select(_db.dispositivos)
          ..orderBy([(t) => OrderingTerm.desc(t.actualizadoEn)])
          ..limit(1))
        .getSingleOrNull();
    return row?.id;
  }

  @override
  Future<HistorySeries> series({
    required int deviceId,
    required EnvVariable variable,
    required DateTime from,
    required DateTime to,
    int targetPoints = 60,
  }) async {
    final col = _column(variable);
    final fromS = _secs(from);
    final toS = _secs(to);
    final span = toS - fromS;
    // Tamaño de cada tramo para no pasar de ~targetPoints puntos.
    final bucket =
        span <= targetPoints ? 1 : (span + targetPoints - 1) ~/ targetPoints;

    // Una sola pasada por SQLite: promedio, mínimo, máximo y cantidad por
    // tramo. Usa el índice (dispositivo_id, fecha_hora).
    final rows = await _db.customSelect(
      'SELECT (fecha_hora / ?) * ? AS b, '
      'AVG($col) AS avg_v, MIN($col) AS min_v, MAX($col) AS max_v, '
      'COUNT($col) AS n '
      'FROM mediciones '
      'WHERE dispositivo_id = ? AND fecha_hora BETWEEN ? AND ? '
      'AND $col IS NOT NULL '
      'GROUP BY b ORDER BY b',
      variables: [
        Variable.withInt(bucket),
        Variable.withInt(bucket),
        Variable.withInt(deviceId),
        Variable.withInt(fromS),
        Variable.withInt(toS),
      ],
      readsFrom: {_db.mediciones},
    ).get();

    if (rows.isEmpty) return HistorySeries.empty;

    final points = <SeriesPoint>[];
    var weightedSum = 0.0;
    var total = 0;
    var max = double.negativeInfinity;
    var min = double.infinity;
    var maxBucket = 0;
    var minBucket = 0;

    for (final r in rows) {
      final b = r.read<int>('b');
      final avg = r.read<double>('avg_v');
      final mn = r.read<double>('min_v');
      final mx = r.read<double>('max_v');
      final n = r.read<int>('n');

      points.add(SeriesPoint(time: _date(b + bucket ~/ 2), value: avg, count: n));
      weightedSum += avg * n;
      total += n;
      if (mx > max) {
        max = mx;
        maxBucket = b;
      }
      if (mn < min) {
        min = mn;
        minBucket = b;
      }
    }

    // La hora exacta del máximo y del mínimo se busca solo dentro de su tramo.
    final maxAt = await _timeOf(col, max, deviceId, maxBucket, bucket, fromS, toS);
    final minAt = await _timeOf(col, min, deviceId, minBucket, bucket, fromS, toS);

    return HistorySeries(
      points: points,
      stats: HistoryStats(
        average: weightedSum / total,
        max: max,
        maxAt: maxAt,
        min: min,
        minAt: minAt,
        count: total,
      ),
    );
  }

  Future<DateTime> _timeOf(String col, double value, int deviceId,
      int bucketStart, int bucket, int fromS, int toS) async {
    final lo = math.max(bucketStart, fromS);
    final hi = math.min(bucketStart + bucket - 1, toS);
    final row = await _db.customSelect(
      'SELECT fecha_hora FROM mediciones '
      'WHERE dispositivo_id = ? AND fecha_hora BETWEEN ? AND ? AND $col = ? '
      'ORDER BY fecha_hora LIMIT 1',
      variables: [
        Variable.withInt(deviceId),
        Variable.withInt(lo),
        Variable.withInt(hi),
        Variable.withReal(value),
      ],
      readsFrom: {_db.mediciones},
    ).getSingleOrNull();
    return _date(row?.read<int>('fecha_hora') ?? lo);
  }

  @override
  Future<List<EnvironmentalMeasurement>> page({
    required int deviceId,
    required DateTime from,
    required DateTime to,
    int limit = 30,
    DateTime? before,
  }) async {
    final fromS = _secs(from);
    final toS = _secs(to);

    final query = _db.select(_db.mediciones)
      ..where((t) =>
          t.dispositivoId.equals(deviceId) &
          t.fechaHora.isBetweenValues(fromS, toS))
      ..orderBy([
        (t) => OrderingTerm.desc(t.fechaHora),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);
    if (before != null) {
      final b = _secs(before);
      query.where((t) => t.fechaHora.isSmallerThanValue(b));
    }

    final rows = await query.get();
    return rows
        .map((r) => EnvironmentalMeasurement(
              id: r.id,
              temperature: r.temperatura,
              soilHumidity: r.humedadSuelo,
              dateTime: _date(r.fechaHora),
              syncStatus: SyncStatus.fromCode(r.estadoSync),
            ))
        .toList();
  }

  @override
  Future<int> count({
    required int deviceId,
    required DateTime from,
    required DateTime to,
  }) async {
    final total = _db.mediciones.id.count();
    final row = await (_db.selectOnly(_db.mediciones)
          ..addColumns([total])
          ..where(_db.mediciones.dispositivoId.equals(deviceId) &
              _db.mediciones.fechaHora.isBetweenValues(_secs(from), _secs(to))))
        .getSingle();
    return row.read(total) ?? 0;
  }
}
