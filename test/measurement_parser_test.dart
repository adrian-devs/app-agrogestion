// Validación de lo que envía el ESP32 (casos CP12, CP13 y CP14).
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/esp32/esp32_client.dart';
import 'package:agrogestion/data/esp32/measurement_parser.dart';

void main() {
  Matcher rejects() => throwsA(isA<Esp32Exception>()
      .having((e) => e.kind, 'kind', Esp32ErrorKind.invalidData));

  group('Medición', () {
    String body({Object? seq = 1, Object? t = 25.5, Object? h = 60}) =>
        '{"seq":$seq,"temperatura":$t,"humedadSuelo":$h}';

    test('una medición válida se acepta', () {
      final r = MeasurementParser.parseMeasurement(body());
      expect(r.seq, 1);
      expect(r.measurement.temperature, 25.5);
    });

    test('CP13: un valor real fuera del rango agronómico NO se descarta', () {
      // 45 °C y 5 % son físicamente posibles: se guardan y generan alerta.
      final r = MeasurementParser.parseMeasurement(body(t: 45, h: 5));
      expect(r.measurement.temperature, 45);
      expect(r.measurement.soilHumidity, 5);
    });

    test('CP12: mediciones corruptas se rechazan sin lanzar errores raros', () {
      final corrupt = [
        '',
        'no es json',
        '[]',
        '"texto"',
        '{',
        '{"seq":1}',
        '{"seq":1,"temperatura":null,"humedadSuelo":60}',
        '{"seq":1,"temperatura":"25","humedadSuelo":60}',
        '{"seq":"1","temperatura":25,"humedadSuelo":60}',
        '{"seq":-1,"temperatura":25,"humedadSuelo":60}',
        '{"seq":1.5,"temperatura":25,"humedadSuelo":60}',
        body(t: '1e999'), // Infinity
        body(h: '-1e999'),
        body(t: 200),
        body(t: -50),
        body(h: 101),
        body(h: -0.5),
      ];
      for (final text in corrupt) {
        expect(() => MeasurementParser.parseMeasurement(text), rejects(),
            reason: 'texto: $text');
      }
    });

    test('los límites físicos exactos se aceptan', () {
      expect(MeasurementParser.parseMeasurement(body(t: -40, h: 0)).measurement.temperature, -40);
      expect(MeasurementParser.parseMeasurement(body(t: 80, h: 100)).measurement.soilHumidity, 100);
    });

    test('un mensaje excesivamente grande se rechaza', () {
      final huge = '{"seq":1,"temperatura":25,"humedadSuelo":60,"x":"${'a' * 5000}"}';
      expect(() => MeasurementParser.parseMeasurement(huge), rejects());
    });
  });

  group('Identificación del dispositivo', () {
    String info({String mac = 'AA:BB:CC:DD:EE:FF', String name = 'esp32-guanabana'}) =>
        '{"dispositivo":"$name","mac":"$mac","version":1}';

    test('un ESP32 válido se acepta y la MAC se normaliza', () {
      expect(MeasurementParser.parseDeviceInfo(info(mac: 'aa:bb:cc:dd:ee:ff')).mac,
          'AA:BB:CC:DD:EE:FF');
    });

    test('otro dispositivo se rechaza', () {
      expect(() => MeasurementParser.parseDeviceInfo(info(name: 'otro')), rejects());
    });

    test('una MAC con formato inválido se rechaza', () {
      for (final mac in ['', '123', 'AA-BB-CC-DD-EE-FF', 'GG:BB:CC:DD:EE:FF', 'AA:BB:CC:DD:EE']) {
        expect(() => MeasurementParser.parseDeviceInfo(info(mac: mac)), rejects(),
            reason: 'mac: $mac');
      }
    });
  });
}
