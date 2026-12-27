import '../data/models/environmental_variable.dart';
import '../data/models/sync_models.dart';

class PreparedMeasurement {
  const PreparedMeasurement({this.items = const [], this.rejection});

  /// Lecturas a enviar (una por variable con valor válido).
  final List<SyncItem> items;

  /// Si no es null, la medición no se envía y se marca como rechazada.
  final String? rejection;
}

/// Convierte una medición local (temperatura + humedad en una fila) en
/// lecturas del servidor (un valor por sensor) y filtra lo que el backend
/// rechazaría: valores vacíos, fuera de rango físico o con fecha inválida.
class SyncMapper {
  static final minDate = DateTime.utc(2025, 1, 1);
  static const futureTolerance = Duration(minutes: 5);

  static PreparedMeasurement prepare(
    PendingMeasurement m,
    Map<EnvVariable, int> sensorIds,
    DateTime nowUtc,
  ) {
    final at = DateTime.fromMillisecondsSinceEpoch(m.epochSeconds * 1000, isUtc: true);
    if (at.isBefore(minDate)) {
      return const PreparedMeasurement(
          rejection: 'Fecha anterior a 2025: revisa la fecha y hora del celular.');
    }
    if (at.isAfter(nowUtc.add(futureTolerance))) {
      return const PreparedMeasurement(
          rejection: 'Fecha en el futuro: revisa la fecha y hora del celular.');
    }

    final iso = isoUtc(at);
    final items = <SyncItem>[];

    void add(EnvVariable v, double? value) {
      final id = sensorIds[v];
      if (id == null || value == null || !value.isFinite) return;
      if (value < v.absoluteMin || value > v.absoluteMax) return; // dato corrupto
      items.add(SyncItem(
        sensorId: id,
        value: double.parse(value.toStringAsFixed(2)),
        recordedAt: iso,
      ));
    }

    add(EnvVariable.temperature, m.temperature);
    add(EnvVariable.humidity, m.humidity);

    if (items.isEmpty) {
      return const PreparedMeasurement(rejection: 'La medición no tiene valores válidos.');
    }
    return PreparedMeasurement(items: items);
  }

  /// 2026-06-15T07:48:59Z (segundos, UTC).
  static String isoUtc(DateTime time) {
    final utc = time.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}'
        'T${two(utc.hour)}:${two(utc.minute)}:${two(utc.second)}Z';
  }
}
