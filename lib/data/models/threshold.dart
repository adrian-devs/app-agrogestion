import 'environmental_variable.dart';

/// Rango permitido de una variable. Un límite en null significa
/// "sin configurar" (no se comprueba).
class Threshold {
  const Threshold({
    required this.variable,
    this.min,
    this.max,
    this.pending = false,
  });

  const Threshold.empty(this.variable)
      : min = null,
        max = null,
        pending = false;

  final EnvVariable variable;
  final double? min;
  final double? max;

  /// true = cambiado en la app y todavía sin enviar al backend.
  final bool pending;

  bool get isConfigured => min != null || max != null;

  /// Los valores iguales al mínimo o al máximo se consideran normales.
  Anomaly? anomalyOf(double value) {
    final lo = min;
    final hi = max;
    if (lo != null && value < lo) return Anomaly.low;
    if (hi != null && value > hi) return Anomaly.high;
    return null;
  }

  /// Devuelve un mensaje de error, o null si los datos son válidos.
  /// El mínimo y el máximo son obligatorios (no hay "rango a medias").
  static String? validate(EnvVariable v, double? min, double? max) {
    if (min == null || max == null) {
      return 'Completa el mínimo y el máximo.';
    }
    if (!min.isFinite || !max.isFinite) {
      return 'Los valores deben ser números finitos.';
    }
    if (min >= max) return 'El mínimo debe ser menor que el máximo.';
    if (min < v.absoluteMin || max > v.absoluteMax) {
      return 'Los valores deben estar entre ${v.absoluteMin.round()} y '
          '${v.absoluteMax.round()} ${v.unit}.';
    }
    return null;
  }
}
