/// Por qué falló una petición al ESP32.
enum Esp32ErrorKind {
  /// No hay respuesta (fuera de la red del ESP32, apagado, tiempo agotado).
  unreachable,

  /// El ESP32 respondió, pero aún no tiene una lectura (HTTP 503).
  notReady,

  /// Respuesta inesperada, incompleta o con valores fuera de rango.
  invalidData,
}

class Esp32Exception implements Exception {
  const Esp32Exception(this.kind, this.message);

  final Esp32ErrorKind kind;
  final String message;

  @override
  String toString() => 'Esp32Exception($kind): $message';
}

/// Contrato de comunicación con el ESP32. Devuelve el cuerpo de la respuesta
/// sin interpretar. Hoy se implementa con HTTP; si luego se cambia el medio
/// (p. ej. BLE), solo se reemplaza esta implementación.
abstract class Esp32Client {
  /// GET /estado
  Future<String> getStatus();

  /// GET /medicion
  Future<String> getMeasurement();

  void close();
}
