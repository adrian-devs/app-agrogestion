// Conversión de una medición local a lecturas del servidor: sin vacíos,
// sin valores imposibles y con el formato exacto que pide el backend.
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';
import 'package:agrogestion/data/models/sync_models.dart';
import 'package:agrogestion/logic/sync_mapper.dart';

void main() {
  final ids = {EnvVariable.temperature: 11, EnvVariable.humidity: 12};
  final now = DateTime.utc(2026, 11, 20, 12);
  final at = DateTime.utc(2026, 11, 20, 10, 30, 5).millisecondsSinceEpoch ~/ 1000;

  PendingMeasurement m({double? t = 28.456, double? h = 65, int? secs}) =>
      PendingMeasurement(
          id: 1, temperature: t, humidity: h, epochSeconds: secs ?? at);

  test('una medición se convierte en dos lecturas (una por sensor)', () {
    final p = SyncMapper.prepare(m(), ids, now);
    expect(p.rejection, isNull);
    expect(p.items, hasLength(2));
    expect(p.items[0].sensorId, 11);
    expect(p.items[0].value, 28.46); // redondeado a 2 decimales
    expect(p.items[1].sensorId, 12);
    expect(p.items[1].value, 65);
    expect(p.items[0].recordedAt, '2026-11-20T10:30:05Z');
  });

  test('un valor vacío (null) no se envía', () {
    final p = SyncMapper.prepare(m(h: null), ids, now);
    expect(p.items, hasLength(1));
    expect(p.items.single.sensorId, 11);
  });

  test('sin ningún valor válido la medición se rechaza y no se envía', () {
    final p = SyncMapper.prepare(m(t: null, h: null), ids, now);
    expect(p.items, isEmpty);
    expect(p.rejection, isNotNull);
  });

  test('un valor fuera del rango físico se descarta (dato corrupto)', () {
    final p = SyncMapper.prepare(m(t: 120, h: 65), ids, now);
    expect(p.items.map((i) => i.sensorId), [12]);
    final both = SyncMapper.prepare(m(t: 120, h: 140), ids, now);
    expect(both.items, isEmpty);
    expect(both.rejection, isNotNull);
  });

  test('los límites físicos exactos son válidos', () {
    final p = SyncMapper.prepare(m(t: -40, h: 100), ids, now);
    expect(p.items, hasLength(2));
  });

  test('fecha anterior a 2025 se rechaza (reloj del celular mal)', () {
    final old = DateTime.utc(2024, 12, 31, 23, 59, 59).millisecondsSinceEpoch ~/ 1000;
    final p = SyncMapper.prepare(m(secs: old), ids, now);
    expect(p.items, isEmpty);
    expect(p.rejection, contains('2025'));
  });

  test('fecha en el futuro se rechaza, con 5 minutos de tolerancia', () {
    final future = now.add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/ 1000;
    expect(SyncMapper.prepare(m(secs: future), ids, now).rejection, isNotNull);
    final near = now.add(const Duration(minutes: 4)).millisecondsSinceEpoch ~/ 1000;
    expect(SyncMapper.prepare(m(secs: near), ids, now).rejection, isNull);
  });

  test('cada lectura lleva solo los 3 campos que acepta el servidor', () {
    final json = SyncMapper.prepare(m(), ids, now).items.first.toJson();
    expect(json.keys.toSet(), {'sensor_id', 'valor', 'fecha_registro'});
    expect(json['sensor_id'], isA<int>());
    expect(json['valor'], isA<num>());
    expect(json['fecha_registro'], isA<String>());
  });
}
