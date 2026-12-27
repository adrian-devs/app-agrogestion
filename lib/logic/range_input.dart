import '../data/models/environmental_variable.dart';

/// Resultado de leer un campo numérico.
class ParsedNumber {
  const ParsedNumber.value(double this.value) : error = null;
  const ParsedNumber.error(String this.error) : value = null;

  final double? value;
  final String? error;
}

/// Convierte el texto de un campo numérico de forma estricta.
///
/// - Un campo vacío o con solo espacios es un ERROR (nunca se convierte en 0).
/// - Solo se aceptan dígitos con signo "-" opcional y un separador decimal.
/// - Se rechazan letras, símbolos, exponentes (1e5), NaN e Infinity.
ParsedNumber parseStrictNumber(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return const ParsedNumber.error('Campo obligatorio');
  if (text.length > 11) return const ParsedNumber.error('Número demasiado largo');
  if (!RegExp(r'^-?\d{1,6}([.,]\d{1,4})?$').hasMatch(text)) {
    return const ParsedNumber.error('Escribe solo números (ej. 25 o 25.5)');
  }
  final value = double.tryParse(text.replaceAll(',', '.'));
  if (value == null || !value.isFinite) {
    return const ParsedNumber.error('Número no válido');
  }
  return ParsedNumber.value(value);
}

/// Resultado de validar el mínimo y el máximo de una variable.
class RangeInputResult {
  const RangeInputResult({this.min, this.max, this.minError, this.maxError});

  final double? min;
  final double? max;
  final String? minError;
  final String? maxError;

  bool get isValid => minError == null && maxError == null && min != null && max != null;
}

String _limits(EnvVariable v) =>
    '${v.absoluteMin.round()} y ${v.absoluteMax.round()} ${v.unit}';

/// Valida los dos campos de un rango antes de guardar nada:
///  - ambos son obligatorios, numéricos y finitos,
///  - dentro de los límites técnicos de la variable,
///  - el mínimo es estrictamente menor que el máximo.
/// El cero es válido solo si se escribió y está dentro de los límites.
RangeInputResult validateRangeInput(EnvVariable v, String minText, String maxText) {
  final a = parseStrictNumber(minText);
  final b = parseStrictNumber(maxText);
  var minError = a.error;
  var maxError = b.error;
  final lo = a.value;
  final hi = b.value;

  if (lo != null && (lo < v.absoluteMin || lo > v.absoluteMax)) {
    minError = 'Debe estar entre ${_limits(v)}';
  }
  if (hi != null && (hi < v.absoluteMin || hi > v.absoluteMax)) {
    maxError = 'Debe estar entre ${_limits(v)}';
  }
  if (minError == null && maxError == null && lo != null && hi != null && lo >= hi) {
    maxError = lo == hi
        ? 'El máximo no puede ser igual al mínimo'
        : 'El máximo debe ser mayor que el mínimo';
  }
  return RangeInputResult(min: lo, max: hi, minError: minError, maxError: maxError);
}
