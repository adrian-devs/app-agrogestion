import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/logic/password_rules.dart';

void main() {
  group('Reglas de contraseña (las mismas del servidor)', () {
    test('acepta una contraseña válida', () {
      expect(PasswordRules.validate('Nueva*123'), isNull);
    });

    test('rechaza cada regla incumplida', () {
      expect(PasswordRules.validate('Ab*1'), contains('8 caracteres'));
      expect(PasswordRules.validate('Contraseña*'), contains('número'));
      expect(PasswordRules.validate('contraseña*1'), contains('mayúscula'));
      expect(PasswordRules.validate('Contraseña1'), contains('especial'));
    });
  });

  group('Enlace de recuperación', () {
    final token = 'ab12' * 16; // 64 caracteres hexadecimales

    test('acepta el código solo', () {
      expect(extractRecoveryToken(token), token);
      expect(extractRecoveryToken('  $token \n'), token);
    });

    test('extrae el código de un enlace completo', () {
      expect(extractRecoveryToken('https://sitio.edu.ec/reset-password?token=$token'), token);
    });

    test('rechaza lo que no es un código válido', () {
      expect(extractRecoveryToken(''), isNull);
      expect(extractRecoveryToken('hola'), isNull);
      expect(extractRecoveryToken('${token}zz'), isNull);
      expect(extractRecoveryToken('https://sitio.edu.ec/reset-password'), isNull);
    });
  });

  test('valida el formato del correo', () {
    expect(isValidEmail('ana@live.uleam.edu.ec'), isTrue);
    expect(isValidEmail(' ana@live.uleam.edu.ec '), isTrue);
    expect(isValidEmail('ana@'), isFalse);
    expect(isValidEmail('ana live@x.com'), isFalse);
    expect(isValidEmail(''), isFalse);
  });
}
