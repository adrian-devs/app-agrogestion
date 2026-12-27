import 'dart:async';

import 'package:flutter/foundation.dart';
import '../core/app_log.dart';

import '../data/local/history_repository.dart';
import '../data/models/environmental_measurement.dart';
import '../data/models/environmental_variable.dart';
import '../data/models/history_models.dart';
import '../data/models/sync_models.dart';

/// Períodos rápidos: últimas 24 horas, 7 días o 30 días.
enum HistoryPreset { day, week, month }

/// Estado de la pantalla de historial: variable, período, gráfico, resumen y
/// lista paginada. Todo se lee de SQLite, sin internet.
class HistoryController extends ChangeNotifier {
  HistoryController(this._repo,
      {DateTime Function()? clock,
      Future<PullResult> Function(DateTime from, DateTime to)? pull})
      : _clock = clock ?? DateTime.now,
        _pull = pull {
    _applyPreset(HistoryPreset.day);
  }

  static const pageSize = 30;
  static const invalidRangeMessage =
      'La fecha inicial no puede ser posterior a la final.';

  final HistoryRepository _repo;
  final DateTime Function() _clock;

  /// Descarga del servidor lo que el teléfono no tiene (null = no disponible).
  final Future<PullResult> Function(DateTime from, DateTime to)? _pull;

  int? _deviceId;
  EnvVariable _variable = EnvVariable.temperature;
  HistoryPreset? _preset = HistoryPreset.day; // null = rango personalizado
  late DateTime _from;
  late DateTime _to;

  HistorySeries _series = HistorySeries.empty;
  final List<EnvironmentalMeasurement> _items = [];
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  String? _error;
  String? _rangeError;
  bool _moreError = false;

  bool _pulling = false;
  String? _pullNote;
  bool _pullWarning = false;
  String? _lastPullKey;
  DateTime? _lastPullAt;

  int _reloadToken = 0;
  int _seriesToken = 0;
  bool _disposed = false;

  EnvVariable get variable => _variable;
  HistoryPreset? get preset => _preset;

  /// Inicio y fin del período (el fin del día elegido llega hasta 23:59:59).
  DateTime get from => _from;
  DateTime get to => _to;

  HistorySeries get series => _series;
  List<EnvironmentalMeasurement> get items => _items;
  int get total => _total;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  bool get hasDevice => _deviceId != null;
  String? get error => _error;
  String? get rangeError => _rangeError;
  bool get moreError => _moreError;

  /// true mientras se consulta el servidor.
  bool get pulling => _pulling;

  /// Aviso sobre los datos del servidor (descargados, sin conexión, error).
  String? get pullNote => _pullNote;
  bool get pullIsWarning => _pullWarning;

  static DateTime _dayStart(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59);

  void _applyPreset(HistoryPreset p) {
    final now = _clock();
    _to = now;
    _from = now.subtract(switch (p) {
      HistoryPreset.day => const Duration(hours: 24),
      HistoryPreset.week => const Duration(days: 7),
      HistoryPreset.month => const Duration(days: 30),
    });
  }

  Future<void> init() async {
    await _resolveDevice();
    await _reload();
  }

  /// Vuelve a leer todo (también recalcula "ahora" en los períodos rápidos).
  Future<void> refresh() async {
    await _resolveDevice();
    if (_preset != null) _applyPreset(_preset!);
    if (_rangeError == null) await _reload(force: true);
  }

  Future<void> _resolveDevice() async {
    try {
      _deviceId = await _repo.activeDeviceId();
    } catch (e) {
      appLog('Error buscando el dispositivo', e);
      _deviceId = null;
    }
  }

  Future<void> selectPreset(HistoryPreset p) {
    _preset = p;
    _rangeError = null;
    _applyPreset(p);
    return _reload();
  }

  Future<void> selectVariable(EnvVariable v) async {
    if (v == _variable) return;
    _variable = v;
    await _loadSeries();
  }

  /// Fecha inicial elegida con el selector (se usa el día completo).
  Future<void> setStart(DateTime day) => _setCustom(start: day);

  /// Fecha final elegida con el selector: incluye hasta las 23:59:59.
  Future<void> setEnd(DateTime day) => _setCustom(end: day);

  Future<void> _setCustom({DateTime? start, DateTime? end}) async {
    final s = _dayStart(start ?? _from);
    final e = _dayStart(end ?? _to);
    _preset = null;
    _from = s;
    _to = _endOfDay(e);

    if (s.isAfter(e)) {
      // No se consulta: se avisa y se espera a que el usuario corrija.
      _rangeError = invalidRangeMessage;
      _notify();
      return;
    }
    _rangeError = null;
    await _reload();
  }

  Future<void> _reload({bool pull = true, bool force = false}) async {
    final token = ++_reloadToken;
    ++_seriesToken;
    _loading = true;
    _error = null;
    _moreError = false;
    _items.clear();
    _hasMore = false;
    _notify();

    final id = _deviceId;
    if (id == null) {
      _series = HistorySeries.empty;
      _total = 0;
      _loading = false;
      _notify();
      return;
    }

    try {
      final series = await _repo.series(
          deviceId: id, variable: _variable, from: _from, to: _to);
      final page = await _repo.page(
          deviceId: id, from: _from, to: _to, limit: pageSize);
      final total = await _repo.count(deviceId: id, from: _from, to: _to);
      if (token != _reloadToken) return; // llegó una consulta más nueva
      _series = series;
      _items.addAll(page);
      _hasMore = page.length == pageSize;
      _total = total;
    } catch (e) {
      if (token != _reloadToken) return;
      appLog('Error leyendo el historial', e);
      _error = 'No se pudo leer el historial guardado.';
    }
    _loading = false;
    _notify();
    if (pull) unawaited(_pullAndRefresh(force: force));
  }

  /// Consulta el servidor y, si había lecturas que el teléfono no tenía, las
  /// guarda y vuelve a leer el historial local. Sin internet o con el servidor
  /// caído el historial sigue mostrando lo guardado en el teléfono.
  Future<void> _pullAndRefresh({bool force = false}) async {
    final pull = _pull;
    if (pull == null || _deviceId == null || _rangeError != null) return;

    final key = '${_preset?.name}|${_from.year}-${_from.month}-${_from.day}|'
        '${_to.year}-${_to.month}-${_to.day}';
    final last = _lastPullAt;
    if (!force &&
        key == _lastPullKey &&
        last != null &&
        _clock().difference(last) < const Duration(minutes: 2)) {
      return; // se consultó hace poco
    }

    final token = _reloadToken;
    _pulling = true;
    _pullNote = null;
    _notify();

    PullResult result;
    try {
      result = await pull(_from, _to);
    } catch (e) {
      appLog('Error consultando el servidor', e);
      result = const PullResult(PullStatus.failed,
          message: 'Ocurrió un error al consultar el servidor.');
    }
    if (token != _reloadToken || _disposed) return; // cambió el período

    _pulling = false;
    _pullWarning = false;
    switch (result.status) {
      case PullStatus.done:
        _lastPullKey = key;
        _lastPullAt = _clock();
        if (result.inserted > 0) {
          _pullNote = 'Se descargaron ${result.inserted} '
              '${result.inserted == 1 ? 'medición nueva' : 'mediciones nuevas'} '
              'del servidor.'
              '${result.truncated ? ' El período tiene más datos: se descargaron los más recientes.' : ''}';
        }
      case PullStatus.offline:
        _pullNote = 'Sin conexión al servidor: se muestran los datos del teléfono.';
      case PullStatus.failed:
        _pullWarning = true;
        _pullNote = 'No se pudo consultar el servidor: ${result.message}';
      case PullStatus.skipped:
        break;
    }
    _notify();
    if (result.status == PullStatus.done && result.inserted > 0) {
      await _reload(pull: false);
    }
  }

  Future<void> _loadSeries() async {
    final id = _deviceId;
    if (id == null || _rangeError != null) {
      _notify();
      return;
    }
    final token = ++_seriesToken;
    try {
      final series = await _repo.series(
          deviceId: id, variable: _variable, from: _from, to: _to);
      if (token != _seriesToken) return;
      _series = series;
      _error = null;
    } catch (e) {
      if (token != _seriesToken) return;
      appLog('Error leyendo la serie', e);
      _error = 'No se pudo leer el historial guardado.';
    }
    _notify();
  }

  Future<void> loadMore() async {
    final id = _deviceId;
    if (id == null ||
        _loading ||
        _loadingMore ||
        !_hasMore ||
        _items.isEmpty) {
      return;
    }
    final token = _reloadToken;
    _loadingMore = true;
    _moreError = false;
    _notify();

    try {
      final page = await _repo.page(
        deviceId: id,
        from: _from,
        to: _to,
        limit: pageSize,
        before: _items.last.dateTime,
      );
      if (token == _reloadToken) {
        _items.addAll(page);
        _hasMore = page.length == pageSize;
      }
    } catch (e) {
      appLog('Error cargando más registros', e);
      if (token == _reloadToken) _moreError = true;
    }
    _loadingMore = false;
    _notify();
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
