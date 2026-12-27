import '../models/environmental_measurement.dart';
import '../models/environmental_variable.dart';
import '../models/history_models.dart';

/// Consultas del historial por rango de fechas. Todo se resuelve en SQLite
/// (agrupando y filtrando allí): nunca se cargan todos los registros.
abstract class HistoryRepository {
  /// Dispositivo registrado más reciente (null si nunca se conectó el ESP32).
  Future<int?> activeDeviceId();

  /// Serie para el gráfico (como máximo ~60 puntos) y resumen del período.
  /// [from] y [to] se incluyen en la consulta.
  Future<HistorySeries> series({
    required int deviceId,
    required EnvVariable variable,
    required DateTime from,
    required DateTime to,
    int targetPoints = 60,
  });

  /// Mediciones del período, de la más reciente a la más antigua.
  /// Para la siguiente página se pasa en [before] la fecha de la última.
  Future<List<EnvironmentalMeasurement>> page({
    required int deviceId,
    required DateTime from,
    required DateTime to,
    int limit = 30,
    DateTime? before,
  });

  Future<int> count({
    required int deviceId,
    required DateTime from,
    required DateTime to,
  });
}
