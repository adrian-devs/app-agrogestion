import 'package:drift/drift.dart';

import '../models/environmental_alert.dart';
import '../models/environmental_measurement.dart';
import '../models/environmental_variable.dart';
import 'alert_repository.dart';
import 'app_database.dart';

class DriftAlertRepository implements AlertRepository {
  DriftAlertRepository(this._db);

  final AppDatabase _db;

  EnvironmentalAlert _map(Alerta r) => EnvironmentalAlert(
        id: r.id,
        variable: EnvVariable.fromCode(r.variable) ?? EnvVariable.temperature,
        anomaly: Anomaly.fromCode(r.anomalia),
        value: r.valor,
        limit: r.limite,
        detectedAt: EnvironmentalMeasurement.fromEpochSeconds(r.detectadaEn),
        resolvedAt: r.resueltaEn == null
            ? null
            : EnvironmentalMeasurement.fromEpochSeconds(r.resueltaEn!),
        read: r.leida == 1,
      );

  @override
  Future<List<EnvironmentalAlert>> openAlerts(int deviceId) async {
    final rows = await (_db.select(_db.alertas)
          ..where((t) => t.dispositivoId.equals(deviceId) & t.resueltaEn.isNull()))
        .get();
    return rows.map(_map).toList();
  }

  @override
  Future<EnvironmentalAlert> create({
    required int deviceId,
    required EnvVariable variable,
    required Anomaly anomaly,
    required double value,
    required double limit,
    required DateTime at,
  }) async {
    final id = await _db.into(_db.alertas).insert(AlertasCompanion(
          dispositivoId: Value(deviceId),
          variable: Value(variable.code),
          anomalia: Value(anomaly.code),
          valor: Value(value),
          limite: Value(limit),
          detectadaEn: Value(EnvironmentalMeasurement.toEpochSeconds(at)),
        ));
    return EnvironmentalAlert(
      id: id,
      variable: variable,
      anomaly: anomaly,
      value: value,
      limit: limit,
      detectedAt: at,
    );
  }

  @override
  Future<void> resolve(int alertId, DateTime at) async {
    await (_db.update(_db.alertas)..where((t) => t.id.equals(alertId))).write(
        AlertasCompanion(
            resueltaEn: Value(EnvironmentalMeasurement.toEpochSeconds(at))));
  }

  @override
  Future<List<EnvironmentalAlert>> getPage(
      {int limit = 30, int? beforeId}) async {
    final query = _db.select(_db.alertas)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(limit);
    if (beforeId != null) {
      query.where((t) => t.id.isSmallerThanValue(beforeId));
    }
    return (await query.get()).map(_map).toList();
  }

  @override
  Future<int> unreadCount() async {
    final total = _db.alertas.id.count();
    final row = await (_db.selectOnly(_db.alertas)
          ..addColumns([total])
          ..where(_db.alertas.leida.equals(0)))
        .getSingle();
    return row.read(total) ?? 0;
  }

  @override
  Future<void> markAllRead() async {
    await (_db.update(_db.alertas)..where((t) => t.leida.equals(0)))
        .write(AlertasCompanion(leida: const Value(1)));
  }
}
