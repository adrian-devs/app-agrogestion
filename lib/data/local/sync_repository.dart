import '../models/environmental_variable.dart';
import '../models/sync_models.dart';

/// Estado de sincronización de las mediciones guardadas en el teléfono.
/// (estado_sync: 0 pendiente, 1 sincronizada, 2 rechazada por el servidor)
abstract class SyncRepository {
  /// Dispositivos que tienen mediciones pendientes.
  Future<List<LocalDevice>> devicesWithPending();

  /// Dispositivo registrado más reciente (el que muestra el historial).
  Future<LocalDevice?> activeDevice();

  /// Guarda en el teléfono lecturas que solo estaban en el servidor.
  /// Empareja temperatura y humedad del mismo segundo en una medición, las
  /// marca como ya sincronizadas y NO toca las que ya existen. Devuelve
  /// cuántas mediciones nuevas se guardaron.
  Future<int> importRemote(int deviceId, List<RemoteSample> samples);

  /// Ids de los sensores en el SERVIDOR, o null si todavía no se conocen.
  Future<Map<EnvVariable, int>?> serverSensorIds(int deviceId);

  /// Guarda la correspondencia sensor local -> id del servidor.
  Future<void> saveSensorIds(int deviceId, List<RemoteSensor> sensors);

  /// Pendientes de un dispositivo, de la más antigua a la más reciente.
  Future<List<PendingMeasurement>> pendingBatch(int deviceId, {int limit = 250});

  /// Marca como sincronizadas o rechazadas. No borra ningún registro.
  Future<void> applyResults({
    required List<int> synced,
    required Map<int, String> rejected,
  });

  /// Conteo rápido de pendientes (usa el índice de pendientes).
  Future<int> pendingCount();

  /// Pendientes, sincronizadas y rechazadas.
  Future<SyncCounts> counts();

  Future<List<RejectedInfo>> recentRejected({int limit = 5});
}
