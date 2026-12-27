import 'environmental_variable.dart';

class EnvironmentalAlert {
  const EnvironmentalAlert({
    required this.id,
    required this.variable,
    required this.anomaly,
    required this.value,
    required this.limit,
    required this.detectedAt,
    this.resolvedAt,
    this.read = false,
  });

  final int id;
  final EnvVariable variable;
  final Anomaly anomaly;

  /// Valor registrado en la medición.
  final double value;

  /// Límite que se incumplió (el mínimo o el máximo).
  final double limit;

  final DateTime detectedAt;

  /// null = la anomalía sigue vigente.
  final DateTime? resolvedAt;
  final bool read;

  bool get isActive => resolvedAt == null;

  EnvironmentalAlert copyWith({DateTime? resolvedAt, bool? read}) =>
      EnvironmentalAlert(
        id: id,
        variable: variable,
        anomaly: anomaly,
        value: value,
        limit: limit,
        detectedAt: detectedAt,
        resolvedAt: resolvedAt ?? this.resolvedAt,
        read: read ?? this.read,
      );
}
