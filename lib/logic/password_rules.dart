/// Reglas de contraseña del backend de login (las mismas que valida el
/// servidor, para avisar antes de enviar).
class PasswordRules {
  static final _digit = RegExp(r'\d');
  static final _upper = RegExp(r'[A-Z]');
  static final _special = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  static bool hasMinLength(String p) => p.length >= 8;
  static bool hasDigit(String p) => _digit.hasMatch(p);
  static bool hasUpper(String p) => _upper.hasMatch(p);
  static bool hasSpecial(String p) => _special.hasMatch(p);

  /// Primer problema encontrado, o null si cumple todo.
  static String? validate(String p) {
    if (!hasMinLength(p)) return 'La contraseña debe tener mínimo 8 caracteres';
    if (!hasDigit(p)) return 'La contraseña debe tener al menos un número';
    if (!hasUpper(p)) return 'La contraseña debe tener al menos una mayúscula';
    if (!hasSpecial(p)) {
      return 'La contraseña debe tener al menos un carácter especial';
    }
    return null;
  }
}

/// Correo con formato válido (mismo criterio básico que el servidor).
bool isValidEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(value.trim());

/// El correo de recuperación trae un enlace con `?token=<64 caracteres>`.
/// Acepta el enlace completo o solo el código. Devuelve null si no es válido.
String? extractRecoveryToken(String input) {
  var t = input.trim();
  if (t.isEmpty) return null;
  final fromQuery = Uri.tryParse(t)?.queryParameters['token'];
  if (fromQuery != null && fromQuery.trim().isNotEmpty) t = fromQuery.trim();
  return RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(t) ? t.toLowerCase() : null;
}
