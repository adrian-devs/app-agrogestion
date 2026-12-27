import 'dart:convert';

import '../models/environmental_measurement.dart';
import 'esp32_client.dart';

class DeviceInfo {
  const DeviceInfo({required this.mac, required this.version});
  final String mac;
  final int version;
}

/// Valida lo que envía el ESP32 y lo convierte a modelos de la app.
/// Cualquier dato incorrecto lanza [Esp32Exception] (nunca rompe la app).
class MeasurementParser {
  static const _deviceName = 'esp32-guanabana';

  /// Las respuestas del ESP32 son pequeñas; algo más grande no es normal.
  static const maxBodyChars = 1024;
  static final _mac = RegExp(r'^([0-9A-F]{2}:){5}[0-9A-F]{2}$');

  static DeviceInfo parseDeviceInfo(String body) {
    final map = _decodeMap(body);
    if (map['dispositivo'] != _deviceName) {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'El dispositivo no es el ESP32 del cultivo.');
    }
    final mac = map['mac'];
    final normalized = mac is String ? mac.trim().toUpperCase() : '';
    if (!_mac.hasMatch(normalized)) {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'El ESP32 envió una dirección MAC no válida.');
    }
    final version = map['version'];
    return DeviceInfo(
      mac: normalized,
      version: version is int ? version : 0,
    );
  }

  static ({int seq, EnvironmentalMeasurement measurement}) parseMeasurement(
    String body, {
    DateTime? now,
  }) {
    final map = _decodeMap(body);
    final seq = map['seq'];
    final temp = map['temperatura'];
    final soil = map['humedadSuelo'];

    if (seq is! int || seq < 0 || temp is! num || soil is! num) {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'Medición incompleta.');
    }
    final t = temp.toDouble();
    final h = soil.toDouble();
    // NaN, Infinity y valores físicamente imposibles. Un valor real fuera del
    // rango agronómico NO se descarta aquí: se guarda y genera alerta.
    if (!t.isFinite || !h.isFinite || t < -40 || t > 80 || h < 0 || h > 100) {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'Valores fuera de rango.');
    }
    return (
      seq: seq,
      measurement: EnvironmentalMeasurement(
        temperature: t,
        soilHumidity: h,
        dateTime: now ?? DateTime.now(),
      ),
    );
  }

  static Map<String, dynamic> _decodeMap(String body) {
    if (body.length > maxBodyChars) {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'Respuesta del ESP32 demasiado grande.');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'Respuesta del ESP32 no válida.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const Esp32Exception(
          Esp32ErrorKind.invalidData, 'Respuesta del ESP32 no válida.');
    }
    return decoded;
  }
}
