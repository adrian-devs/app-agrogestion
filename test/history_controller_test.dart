// Lógica del filtro por fechas, sin base de datos (repositorio en memoria).
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/local/history_repository.dart';
import 'package:agrogestion/data/models/environmental_measurement.dart';
import 'package:agrogestion/data/models/environmental_variable.dart';
import 'package:agrogestion/data/models/history_models.dart';
import 'package:agrogestion/data/models/sync_models.dart';
import 'package:agrogestion/logic/history_controller.dart';

class FakeHistory implements HistoryRepository {
  final List<({DateTime from, DateTime to})> calls = [];

  @override
  Future<int?> activeDeviceId() async => 1;

  @override
  Future<HistorySeries> series({
    required int deviceId,
    required EnvVariable variable,
    required DateTime from,
    required DateTime to,
    int targetPoints = 60,
  }) async {
    calls.add((from: from, to: to));
    return HistorySeries.empty;
  }

  @override
  Future<List<EnvironmentalMeasurement>> page({
    required int deviceId,
    required DateTime from,
    required DateTime to,
    int limit = 30,
    DateTime? before,
  }) async =>
      [];

  @override
  Future<int> count(
          {required int deviceId,
          required DateTime from,
          required DateTime to}) async =>
      0;
}

void main() {
  late FakeHistory repo;
  late HistoryController c;
  final now = DateTime(2026, 11, 20, 15, 30);

  setUp(() async {
    repo = FakeHistory();
    c = HistoryController(repo, clock: () => now);
    await c.init();
  });

  test('por defecto muestra las últimas 24 horas', () {
    expect(c.preset, HistoryPreset.day);
    expect(c.to, now);
    expect(c.from, now.subtract(const Duration(hours: 24)));
  });

  test('semana y mes usan 7 y 30 días', () async {
    await c.selectPreset(HistoryPreset.week);
    expect(c.from, now.subtract(const Duration(days: 7)));
    await c.selectPreset(HistoryPreset.month);
    expect(c.from, now.subtract(const Duration(days: 30)));
  });

  test('la fecha final incluye todo el día hasta las 23:59:59', () async {
    await c.setStart(DateTime(2026, 10, 30));
    await c.setEnd(DateTime(2026, 11, 15));
    expect(c.preset, isNull);
    expect(c.from, DateTime(2026, 10, 30, 0, 0, 0));
    expect(c.to, DateTime(2026, 11, 15, 23, 59, 59));
    expect(c.rangeError, isNull);
    expect(repo.calls.last.to, DateTime(2026, 11, 15, 23, 59, 59));
  });

  test('una fecha inicial posterior a la final no consulta y avisa', () async {
    await c.setStart(DateTime(2026, 10, 1));
    await c.setEnd(DateTime(2026, 10, 10));
    final queries = repo.calls.length;

    await c.setStart(DateTime(2026, 10, 20)); // posterior a la final
    expect(c.rangeError, HistoryController.invalidRangeMessage);
    expect(repo.calls.length, queries); // no se hizo ninguna consulta nueva

    await c.setStart(DateTime(2026, 10, 5)); // se corrige
    expect(c.rangeError, isNull);
    expect(repo.calls.length, queries + 1);
  });

  test('inicio y fin el mismo día es un rango válido', () async {
    await c.setStart(DateTime(2026, 11, 3));
    await c.setEnd(DateTime(2026, 11, 3));
    expect(c.rangeError, isNull);
    expect(c.from, DateTime(2026, 11, 3));
    expect(c.to, DateTime(2026, 11, 3, 23, 59, 59));
  });

  test('cambiar de variable vuelve a leer la serie con el mismo período',
      () async {
    final before = repo.calls.length;
    await c.selectVariable(EnvVariable.humidity);
    expect(c.variable, EnvVariable.humidity);
    expect(repo.calls.length, before + 1);
    expect(repo.calls.last.from, c.from);
  });

  group('Datos del servidor', () {
    late FakeHistory r2;

    setUp(() => r2 = FakeHistory());

    test('si el servidor tenía lecturas nuevas, las muestra (vuelve a leer)',
        () async {
      var pulls = 0;
      final c2 = HistoryController(r2, clock: () => now, pull: (from, to) async {
        pulls++;
        return const PullResult(PullStatus.done, inserted: 3);
      });
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(pulls, 1);
      expect(r2.calls.length, 2); // lectura inicial + lectura tras descargar
      expect(c2.pullNote, contains('3'));
      c2.dispose();
    });

    test('sin lecturas nuevas no hace una segunda lectura', () async {
      final c2 = HistoryController(r2,
          clock: () => now,
          pull: (from, to) async => const PullResult(PullStatus.done));
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(r2.calls.length, 1);
      expect(c2.pullNote, isNull);
      c2.dispose();
    });

    test('sin conexión avisa y deja los datos del teléfono', () async {
      final c2 = HistoryController(r2,
          clock: () => now,
          pull: (from, to) async => const PullResult(PullStatus.offline));
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(c2.pullNote, contains('Sin conexión'));
      expect(c2.pullIsWarning, isFalse);
      expect(c2.error, isNull);
      c2.dispose();
    });

    test('si el servidor falla, avisa pero el historial local sigue', () async {
      final c2 = HistoryController(r2,
          clock: () => now,
          pull: (from, to) async =>
              const PullResult(PullStatus.failed, message: 'sin ruta'));
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(c2.pullNote, contains('sin ruta'));
      expect(c2.pullIsWarning, isTrue);
      expect(c2.error, isNull);
      expect(c2.loading, isFalse);
      c2.dispose();
    });

    test('una excepción al consultar el servidor no rompe la pantalla', () async {
      final c2 = HistoryController(r2,
          clock: () => now, pull: (from, to) async => throw StateError('boom'));
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(c2.pullIsWarning, isTrue);
      expect(c2.loading, isFalse);
      c2.dispose();
    });

    test('no vuelve a consultar el mismo período enseguida, salvo al actualizar',
        () async {
      var pulls = 0;
      final c2 = HistoryController(r2, clock: () => now, pull: (from, to) async {
        pulls++;
        return const PullResult(PullStatus.done);
      });
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await c2.selectPreset(HistoryPreset.day); // mismo período
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(pulls, 1);

      await c2.refresh(); // el usuario tira para actualizar
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(pulls, 2);
      c2.dispose();
    });

    test('al cambiar de período consulta de nuevo', () async {
      var pulls = 0;
      final c2 = HistoryController(r2, clock: () => now, pull: (from, to) async {
        pulls++;
        return const PullResult(PullStatus.done);
      });
      await c2.init();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await c2.selectPreset(HistoryPreset.week);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(pulls, 2);
      c2.dispose();
    });
  });
}
