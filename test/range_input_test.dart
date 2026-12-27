// Validación estricta del formulario de rangos (casos CP01 a CP10).
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';
import 'package:agrogestion/logic/range_input.dart';

void main() {
  const t = EnvVariable.temperature;
  const h = EnvVariable.humidity;

  group('Lectura de números', () {
    test('un campo vacío NO se convierte en cero: es un error', () {
      final r = parseStrictNumber('');
      expect(r.value, isNull);
      expect(r.error, isNotNull);
    });

    test('CP02: solo espacios es un error, no cero', () {
      for (final s in [' ', '   ', '\t', '\n']) {
        final r = parseStrictNumber(s);
        expect(r.value, isNull, reason: 'texto: "$s"');
        expect(r.error, isNotNull);
      }
    });

    test('CP03: letras y símbolos se rechazan', () {
      for (final s in ['abc', '12a', 'a12', '1,2,3', '1.2.3', '--5', '5-', '12%', r'\$5', '１２']) {
        expect(parseStrictNumber(s).value, isNull, reason: 'texto: "$s"');
      }
    });

    test('NaN, Infinity y notación científica se rechazan', () {
      for (final s in ['NaN', 'nan', 'Infinity', '-Infinity', 'inf', '1e5', '1E5', '1e999', '0x1F', '+5']) {
        expect(parseStrictNumber(s).value, isNull, reason: 'texto: "$s"');
      }
    });

    test('CP07: acepta enteros y decimales (punto o coma)', () {
      expect(parseStrictNumber('25').value, 25);
      expect(parseStrictNumber('25.5').value, 25.5);
      expect(parseStrictNumber('25,5').value, 25.5);
      expect(parseStrictNumber(' 25.5 ').value, 25.5); // recorta espacios
      expect(parseStrictNumber('-12.25').value, -12.25);
    });

    test('CP06: el cero escrito explícitamente es válido', () {
      expect(parseStrictNumber('0').value, 0);
      expect(parseStrictNumber('0.0').value, 0);
    });

    test('rechaza números demasiado largos', () {
      expect(parseStrictNumber('1234567890123').value, isNull);
    });
  });

  group('Rango de temperatura (-40 a 80 °C)', () {
    test('25 - 32 es válido', () {
      final r = validateRangeInput(t, '25', '32');
      expect(r.isValid, isTrue);
      expect(r.min, 25);
      expect(r.max, 32);
    });

    test('CP04: mínimo mayor que el máximo (32 - 30)', () {
      final r = validateRangeInput(t, '32', '30');
      expect(r.isValid, isFalse);
      expect(r.maxError, contains('mayor'));
    });

    test('CP05: límites iguales (30 - 30)', () {
      final r = validateRangeInput(t, '30', '30');
      expect(r.isValid, isFalse);
      expect(r.maxError, contains('igual'));
    });

    test('CP01: vacío - 30', () {
      final r = validateRangeInput(t, '', '30');
      expect(r.isValid, isFalse);
      expect(r.minError, isNotNull);
      expect(r.maxError, isNull);
    });

    test('CP01: 25 - vacío y vacío - vacío', () {
      expect(validateRangeInput(t, '25', '').isValid, isFalse);
      final both = validateRangeInput(t, '', '');
      expect(both.isValid, isFalse);
      expect(both.minError, isNotNull);
      expect(both.maxError, isNotNull);
    });

    test('límites técnicos: -40 y 80 son válidos, fuera de ellos no', () {
      expect(validateRangeInput(t, '-40', '80').isValid, isTrue);
      expect(validateRangeInput(t, '-41', '10').minError, contains('-40'));
      expect(validateRangeInput(t, '10', '81').maxError, contains('80'));
    });

    test('un cero escrito NO se confunde con vacío: 0 - 30 es válido', () {
      expect(validateRangeInput(t, '0', '30').isValid, isTrue);
    });

    test('un rango con letras no se guarda a medias', () {
      final r = validateRangeInput(t, '20', 'abc');
      expect(r.isValid, isFalse);
      expect(r.min, 20);
      expect(r.max, isNull);
    });
  });

  group('Rango de humedad del suelo (0 a 100 %)', () {
    test('CP10: un rango bien configurado es válido', () {
      expect(validateRangeInput(h, '45', '80').isValid, isTrue);
    });

    test('CP06: 0 - 60 es válido', () {
      final r = validateRangeInput(h, '0', '60');
      expect(r.isValid, isTrue);
      expect(r.min, 0);
    });

    test('CP08: humedad mayor que 100 %', () {
      expect(validateRangeInput(h, '50', '101').maxError, contains('100'));
      expect(validateRangeInput(h, '101', '150').isValid, isFalse);
    });

    test('CP09: humedad negativa', () {
      expect(validateRangeInput(h, '-1', '50').minError, contains('0'));
      expect(validateRangeInput(h, '-10', '-5').isValid, isFalse);
    });

    test('0 - 100 es válido; 100 - 100 y 60 - vacío no', () {
      expect(validateRangeInput(h, '0', '100').isValid, isTrue);
      expect(validateRangeInput(h, '100', '100').isValid, isFalse);
      expect(validateRangeInput(h, '60', '').isValid, isFalse);
    });

    test('vacío - vacío no es válido', () {
      expect(validateRangeInput(h, '', '').isValid, isFalse);
    });
  });
}
