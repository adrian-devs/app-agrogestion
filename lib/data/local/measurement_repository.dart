import '../models/environmental_measurement.dart';

/// Acceso a las mediciones guardadas en el teléfono.
abstract class MeasurementRepository {
  /// Devuelve el id local del dispositivo con esa MAC, creándolo si no existe.
  Future<int> ensureDevice(String mac);

  /// Guarda una medición. Devuelve false si ya existía una con la misma
  /// fecha y hora para ese dispositivo (no se duplica).
  Future<bool> save(int deviceId, EnvironmentalMeasurement measurement,
      {int? seq});

  /// Mediciones de la más reciente a la más antigua. Para la siguiente página
  /// se pasa en [before] la fecha de la última medición recibida.
  Future<List<EnvironmentalMeasurement>> getPage(
      {int limit = 30, DateTime? before});

  Future<int> count();
}
