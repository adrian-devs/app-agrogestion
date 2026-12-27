import '../models/environmental_alert.dart';
import '../models/environmental_variable.dart';

/// Alertas guardadas en el teléfono (tabla `alertas`).
abstract class AlertRepository {
  /// Alertas vigentes (anomalía que todavía no se normaliza).
  Future<List<EnvironmentalAlert>> openAlerts(int deviceId);

  Future<EnvironmentalAlert> create({
    required int deviceId,
    required EnvVariable variable,
    required Anomaly anomaly,
    required double value,
    required double limit,
    required DateTime at,
  });

  /// Marca la alerta como normalizada.
  Future<void> resolve(int alertId, DateTime at);

  /// De la más reciente a la más antigua. Para la siguiente página se pasa
  /// el id de la última alerta recibida en [beforeId].
  Future<List<EnvironmentalAlert>> getPage({int limit = 30, int? beforeId});

  Future<int> unreadCount();

  Future<void> markAllRead();
}
