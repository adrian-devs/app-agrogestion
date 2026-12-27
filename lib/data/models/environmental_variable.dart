import 'environmental_measurement.dart';

/// Variables ambientales que tienen rango y alertas.
/// (La luminosidad fue retirada del alcance del proyecto.)
enum EnvVariable {
  temperature('TEMPERATURA', 'Temperatura', '°C', -40, 80),
  humidity('HUMEDAD', 'Humedad del suelo', '%', 0, 100);

  const EnvVariable(
      this.code, this.label, this.unit, this.absoluteMin, this.absoluteMax);

  /// Valor guardado en SQLite (`sensores.tipo`, `alertas.variable`).
  final String code;
  final String label;
  final String unit;

  /// Límites físicos válidos para configurar un rango.
  final double absoluteMin;
  final double absoluteMax;

  double? valueOf(EnvironmentalMeasurement m) => switch (this) {
        EnvVariable.temperature => m.temperature,
        EnvVariable.humidity => m.soilHumidity,
      };

  static EnvVariable? fromCode(String code) {
    for (final v in values) {
      if (v.code == code) return v;
    }
    return null;
  }
}

/// Tipo de anomalía: por debajo del mínimo o por encima del máximo.
enum Anomaly {
  low('INFERIOR'),
  high('SUPERIOR');

  const Anomaly(this.code);
  final String code;

  static Anomaly fromCode(String code) =>
      Anomaly.values.firstWhere((a) => a.code == code, orElse: () => Anomaly.low);
}
