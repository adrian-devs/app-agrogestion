import 'environmental_variable.dart';

/// Medición local pendiente de enviar.
class PendingMeasurement {
  const PendingMeasurement({
    required this.id,
    required this.temperature,
    required this.humidity,
    required this.epochSeconds,
  });

  final int id;
  final double? temperature;
  final double? humidity;

  /// Fecha original de la medición (segundos Unix UTC).
  final int epochSeconds;
}

class LocalDevice {
  const LocalDevice({required this.id, required this.mac});
  final int id;
  final String mac;
}

class SyncCounts {
  const SyncCounts({this.pending = 0, this.synced = 0, this.rejected = 0});
  final int pending;
  final int synced;
  final int rejected;
  int get total => pending + synced + rejected;
}

class RejectedInfo {
  const RejectedInfo({required this.dateTime, required this.reason});
  final DateTime dateTime;
  final String? reason;
}

/// Un sensor tal como lo devuelve el servidor.
class RemoteSensor {
  const RemoteSensor({
    required this.id,
    required this.variable,
    this.mac,
    this.deviceName,
    this.loteId,
    this.loteCodigo,
    this.loteNombre,
  });

  final int id;
  final EnvVariable variable;
  final String? mac;
  final String? deviceName;
  final int? loteId;
  final String? loteCodigo;
  final String? loteNombre;
}

/// Una lectura lista para enviar (un valor de un sensor).
class SyncItem {
  const SyncItem({
    required this.sensorId,
    required this.value,
    required this.recordedAt,
  });

  final int sensorId;
  final double value;

  /// ISO 8601 en UTC, ej. 2026-06-15T07:48:59Z
  final String recordedAt;

  // Solo los campos que el servidor acepta (cualquier otro devuelve 400).
  Map<String, Object> toJson() => {
        'sensor_id': sensorId,
        'valor': value,
        'fecha_registro': recordedAt,
      };
}

enum RemoteState { accepted, duplicate, rejected }

class RemoteResult {
  const RemoteResult({required this.index, required this.state, this.reason});
  final int index;
  final RemoteState state;
  final String? reason;
}

/// Una lectura tal como la devuelve el servidor (un valor de un sensor).
class RemoteReading {
  const RemoteReading({required this.value, required this.at});
  final double value;

  /// Fecha de la lectura en UTC.
  final DateTime at;
}

class RemotePage {
  const RemotePage({
    required this.total,
    required this.page,
    required this.pages,
    required this.items,
  });

  final int total;
  final int page;
  final int pages;
  final List<RemoteReading> items;
}

/// Un valor del servidor listo para guardarse en el teléfono.
class RemoteSample {
  const RemoteSample({
    required this.variable,
    required this.epochSeconds,
    required this.value,
  });

  final EnvVariable variable;
  final int epochSeconds;
  final double value;
}

enum PullStatus { skipped, offline, done, failed }

/// Resultado de descargar del servidor las lecturas de un período.
class PullResult {
  const PullResult(
    this.status, {
    this.inserted = 0,
    this.truncated = false,
    this.message,
  });

  final PullStatus status;

  /// Mediciones nuevas guardadas en el teléfono.
  final int inserted;

  /// true si el período tenía más lecturas de las que se descargan de una vez.
  final bool truncated;
  final String? message;
}
