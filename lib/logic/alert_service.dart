import 'dart:async';

import 'package:flutter/foundation.dart';
import '../core/app_log.dart';

import '../data/local/alert_repository.dart';
import '../data/local/threshold_repository.dart';
import '../data/models/environmental_alert.dart';
import '../data/models/environmental_measurement.dart';
import '../data/models/environmental_variable.dart';
import '../data/models/threshold.dart';

/// Rangos + validación automática + alertas.
///
/// Cómo evita alertas repetidas: guarda en memoria la condición actual de cada
/// variable (normal / inferior / superior). Solo cuando ESA condición cambia se
/// toca la base de datos; mientras la anomalía persiste, cada lectura se
/// resuelve con una simple comparación en memoria. Además la tabla `alertas`
/// tiene un índice único que impide dos alertas vigentes de la misma variable.
class AlertService extends ChangeNotifier {
  AlertService({
    required ThresholdRepository thresholds,
    required AlertRepository alerts,
    // Quién puede modificar los rangos lo decide la sesión (docente o
    // administrador). Si no se indica, nadie puede (mínimo privilegio).
    bool Function()? canEditThresholds,
  })  : _thresholdRepo = thresholds,
        _alertRepo = alerts,
        _canEdit = canEditThresholds ?? (() => false);

  final ThresholdRepository _thresholdRepo;
  final AlertRepository _alertRepo;
  final bool Function() _canEdit;
  bool _saving = false;

  int? _deviceId;
  Map<EnvVariable, Threshold> _thresholds = {
    for (final v in EnvVariable.values) v: Threshold.empty(v),
  };

  /// Condición actual por variable (null = normal).
  final Map<EnvVariable, Anomaly?> _current = {};

  /// Alerta vigente por variable.
  final Map<EnvVariable, EnvironmentalAlert> _open = {};

  int _unread = 0;
  int _version = 0;
  EnvironmentalMeasurement? _last;
  EnvironmentalAlert? _latestAlert;
  String? _error;
  bool _disposed = false;

  // Las escrituras a SQLite se ejecutan de una en una, en orden.
  Future<void> _queue = Future.value();

  int? get deviceId => _deviceId;
  Map<EnvVariable, Threshold> get thresholds => _thresholds;
  int get unreadCount => _unread;

  /// Sube cada vez que cambia la lista de alertas (nueva o normalizada).
  int get version => _version;

  /// Última alerta creada (para avisar al usuario).
  EnvironmentalAlert? get latestAlert => _latestAlert;
  String? get error => _error;

  /// Espera a que terminen las escrituras pendientes (útil en pruebas).
  Future<void> whenIdle() => _queue;

  Future<T> _run<T>(Future<T> Function() job) {
    final next = _queue.then((_) => job());
    _queue = next.then((_) {}, onError: (Object _) {});
    return next;
  }

  /// El controlador lo llama al registrar/encontrar el dispositivo.
  Future<void> attachDevice(int deviceId) {
    _deviceId = deviceId;
    return _run(_load);
  }

  /// Carga rangos y alertas del dispositivo conocido, aunque no haya conexión
  /// con el ESP32 (por ejemplo, para consultar los umbrales).
  Future<void> refresh() async {
    _deviceId ??= await _thresholdRepo.activeDeviceId();
    if (_deviceId != null) await _run(_load);
  }

  Future<void> _load() async {
    final id = _deviceId;
    if (id == null) return;
    try {
      final loaded = await _thresholdRepo.getAll(id);
      final open = await _alertRepo.openAlerts(id);
      final unread = await _alertRepo.unreadCount();

      _thresholds = loaded;
      _open
        ..clear()
        ..addEntries(open.map((a) => MapEntry(a.variable, a)));
      _current
        ..clear()
        ..addEntries(open.map((a) => MapEntry(a.variable, a.anomaly)));
      _unread = unread;
      _error = null;
    } catch (e) {
      _error = 'No se pudieron cargar los rangos y las alertas.';
      appLog('Error cargando rangos/alertas', e);
    }
    _notify();
  }

  /// Compara una medición con los rangos. Nunca lanza ni interrumpe la
  /// recepción ni el guardado de mediciones.
  void evaluate(EnvironmentalMeasurement m) {
    _last = m;
    final id = _deviceId;
    if (id == null) return;

    for (final variable in EnvVariable.values) {
      final value = variable.valueOf(m);
      if (value == null) continue;

      final threshold = _thresholds[variable] ?? Threshold.empty(variable);
      final next = threshold.anomalyOf(value);
      final previous = _current[variable];
      if (next == previous) continue; // misma condición: nada que hacer

      _current[variable] = next; // se marca ya: evita duplicados
      unawaited(_run(() =>
          _transition(id, variable, previous, next, value, threshold, m.dateTime)));
    }
  }

  Future<void> _transition(
    int deviceId,
    EnvVariable variable,
    Anomaly? previous,
    Anomaly? next,
    double value,
    Threshold threshold,
    DateTime at,
  ) async {
    try {
      // La condición anterior terminó: se cierra su alerta.
      final open = _open[variable];
      if (open != null) {
        await _alertRepo.resolve(open.id, at);
        _open.remove(variable);
      }
      // Hay una condición nueva (incluye pasar de inferior a superior).
      if (next != null) {
        final limit = next == Anomaly.low ? threshold.min! : threshold.max!;
        final alert = await _alertRepo.create(
          deviceId: deviceId,
          variable: variable,
          anomaly: next,
          value: value,
          limit: limit,
          at: at,
        );
        _open[variable] = alert;
        _latestAlert = alert;
        _unread++;
      }
      _version++;
      _error = null;
    } catch (e) {
      // Se restaura la condición para reintentar con la siguiente lectura.
      _current[variable] = previous;
      _error = 'No se pudo registrar la alerta.';
      appLog('Error registrando alerta', e);
    }
    _notify();
  }

  /// Guarda los rangos indicados de una sola vez. Devuelve un mensaje de
  /// error, o null si se guardó.
  ///
  /// - Exige permiso (la pantalla no es la única barrera).
  /// - Valida TODO antes de tocar nada: si un valor es inválido no se guarda
  ///   ninguno.
  /// - Se guarda en una transacción; si falla, la configuración anterior queda
  ///   intacta y la memoria no cambia.
  Future<String?> saveThresholds(
      Map<EnvVariable, ({double? min, double? max})> ranges) async {
    if (!_canEdit()) return 'No tienes permiso para modificar los rangos.';
    if (ranges.isEmpty) return 'No hay cambios para guardar.';
    if (_saving) return 'Ya se está guardando. Espera un momento.';

    for (final e in ranges.entries) {
      final invalid = Threshold.validate(e.key, e.value.min, e.value.max);
      if (invalid != null) return '${e.key.label}: $invalid';
    }

    final id = _deviceId;
    if (id == null) {
      return 'Conéctate al ESP32 al menos una vez para configurar los rangos.';
    }

    final list = [
      for (final e in ranges.entries)
        Threshold(
            variable: e.key, min: e.value.min, max: e.value.max, pending: true),
    ];

    _saving = true;
    try {
      await _run(() => _thresholdRepo.saveAll(id, list));
    } catch (e) {
      appLog('Error guardando rangos', e);
      return 'No se pudieron guardar los rangos. Se conservó la configuración anterior.';
    } finally {
      _saving = false;
    }

    // Solo después de guardar correctamente se actualiza lo que se usa para
    // comparar las mediciones.
    _thresholds = {..._thresholds, for (final t in list) t.variable: t};
    final last = _last;
    if (last != null) evaluate(last); // aplica los nuevos rangos de inmediato
    _notify();
    return null;
  }

  /// Un solo rango (se mantiene por compatibilidad).
  Future<String?> saveThreshold(EnvVariable variable,
          {double? min, double? max}) =>
      saveThresholds({variable: (min: min, max: max)});

  Future<List<EnvironmentalAlert>> alertsPage(
          {int limit = 30, int? beforeId}) =>
      _alertRepo.getPage(limit: limit, beforeId: beforeId);

  Future<void> markAllRead() async {
    if (_unread == 0) return;
    try {
      await _run(_alertRepo.markAllRead);
      _unread = 0;
      _notify();
    } catch (e) {
      appLog('Error marcando alertas como leídas', e);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
