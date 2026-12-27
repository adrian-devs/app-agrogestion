import '../models/environmental_variable.dart';
import '../models/threshold.dart';

/// Rangos ambientales guardados en el teléfono (tabla `sensores`).
abstract class ThresholdRepository {
  /// Dispositivo registrado más reciente (null si nunca se conectó el ESP32).
  Future<int?> activeDeviceId();

  /// Siempre devuelve las dos variables; las no configuradas van vacías.
  Future<Map<EnvVariable, Threshold>> getAll(int deviceId);

  /// Guarda el rango y lo marca como pendiente de enviar al backend.
  Future<void> save(int deviceId, Threshold threshold);

  /// Guarda varios rangos en UNA sola transacción: o se guardan todos o no se
  /// guarda ninguno (la configuración anterior se conserva si algo falla).
  Future<void> saveAll(int deviceId, List<Threshold> thresholds);
}
