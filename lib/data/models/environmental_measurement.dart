/// Estado de sincronización (columna `estado_sync`). La sincronización
/// en sí se implementa en un sprint posterior.
enum SyncStatus {
  pending(0),
  synced(1),
  rejected(2);

  const SyncStatus(this.code);
  final int code;

  static SyncStatus fromCode(int? code) => SyncStatus.values.firstWhere(
        (s) => s.code == code,
        orElse: () => SyncStatus.pending,
      );
}

/// Una medición ambiental. La fecha y hora la asigna la app al recibirla
/// (el ESP32 no tiene reloj).
class EnvironmentalMeasurement {
  const EnvironmentalMeasurement({
    this.id,
    required this.temperature,
    required this.soilHumidity,
    required this.dateTime,
    this.syncStatus = SyncStatus.pending,
  });

  /// Lo asigna SQLite al guardar.
  final int? id;

  /// °C. null = el sensor falló en esa lectura (solo puede venir de la base).
  final double? temperature;

  /// % (0 a 100). null = el sensor falló en esa lectura.
  final double? soilHumidity;

  final DateTime dateTime;
  final SyncStatus syncStatus;

  /// Fechas en la base: segundos Unix UTC.
  static int toEpochSeconds(DateTime t) =>
      t.toUtc().millisecondsSinceEpoch ~/ 1000;

  /// De segundos Unix UTC a la hora local del teléfono.
  static DateTime fromEpochSeconds(int seconds) =>
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true)
          .toLocal();
}
