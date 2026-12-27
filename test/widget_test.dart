import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/esp32/esp32_client.dart';
import 'package:agrogestion/data/esp32/measurement_parser.dart';
import 'package:agrogestion/data/models/environmental_measurement.dart';

void main() {
  group('Validación de datos del ESP32', () {
    test('parsea una medición válida', () {
      final r = MeasurementParser.parseMeasurement(
          '{"seq":1,"temperatura":28.5,"humedadSuelo":65}');
      expect(r.seq, 1);
      expect(r.measurement.temperature, 28.5);
      expect(r.measurement.soilHumidity, 65);
    });

    test('rechaza una medición incompleta (no se guarda)', () {
      expect(
        () => MeasurementParser.parseMeasurement(
            '{"seq":1,"temperatura":null,"humedadSuelo":65}'),
        throwsA(isA<Esp32Exception>()),
      );
    });

    test('rechaza valores fuera de rango (no se guarda)', () {
      expect(
        () => MeasurementParser.parseMeasurement(
            '{"seq":1,"temperatura":28.5,"humedadSuelo":140}'),
        throwsA(isA<Esp32Exception>()),
      );
    });
  });

  group('Fechas y estado de sincronización', () {
    test('la fecha se guarda en segundos Unix UTC y se recupera igual', () {
      final t = DateTime.utc(2026, 10, 25, 12);
      final seconds = EnvironmentalMeasurement.toEpochSeconds(t);
      expect(seconds, t.millisecondsSinceEpoch ~/ 1000);
      expect(EnvironmentalMeasurement.fromEpochSeconds(seconds).toUtc(), t);
    });

    test('un estado de sincronización desconocido se trata como pendiente', () {
      expect(SyncStatus.fromCode(0), SyncStatus.pending);
      expect(SyncStatus.fromCode(1), SyncStatus.synced);
      expect(SyncStatus.fromCode(99), SyncStatus.pending);
    });
  });
}
