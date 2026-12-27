import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import '../core/app_log.dart';

import '../core/api_config.dart';
import '../data/local/sync_repository.dart';
import '../data/models/environmental_variable.dart';
import '../data/models/sync_models.dart';
import '../data/remote/auth_service.dart';
import '../data/remote/http_gateway.dart';
import '../data/remote/monitoring_api.dart';
import 'sync_mapper.dart';

/// Interrumpe la sincronización con un mensaje para el usuario.
class _Stop implements Exception {
  const _Stop(this.message, {this.ok = false});
  final String message;
  final bool ok;
}

/// Envía al servidor las mediciones pendientes de SQLite.
///
/// - Nunca borra mediciones: solo cambia su estado (pendiente / sincronizada /
///   rechazada).
/// - Todo error de red o del servidor deja las mediciones como pendientes.
/// - Las consultas a SQLite son cortas y no se mantiene ninguna transacción
///   abierta durante el envío, así que la recepción del ESP32, las alertas y
///   el historial siguen trabajando mientras se sincroniza.
/// - Una sola sincronización a la vez, en tandas una detrás de otra.
class SyncService extends ChangeNotifier {
  SyncService({
    required SyncRepository repo,
    required RemoteApi api,
    required AuthGate auth,
    required InternetProbe probe,
    this.batchSize = 250, // 250 mediciones = hasta 500 lecturas (límite del servidor)
    this.pauseBetweenBatches = const Duration(milliseconds: 3200), // < 20 solicitudes/min
    String? Function()? configCheck,
    Future<void> Function(Duration)? delay,
    DateTime Function()? clock,
    this.onSessionExpired,
    this.pullPause = const Duration(milliseconds: 1200), // < 60 consultas/min
  })  : assert(batchSize > 0 && batchSize * 2 <= 500),
        _repo = repo,
        _api = api,
        _auth = auth,
        _probe = probe,
        _configCheck = configCheck ?? ApiConfig.validate,
        _delay = delay ?? Future<void>.delayed,
        _clock = clock ?? DateTime.now;

  final SyncRepository _repo;
  final RemoteApi _api;
  final AuthGate _auth;
  final InternetProbe _probe;
  final String? Function() _configCheck;
  final Future<void> Function(Duration) _delay;
  final DateTime Function() _clock;

  final int batchSize;
  final Duration pullPause;

  /// Lecturas por página al descargar y máximo de páginas por sensor.
  static const pullPageLimit = 1000;
  static const pullMaxPages = 5;

  /// Se llama cuando el servidor da la sesión por terminada (hay que iniciar
  /// sesión otra vez). Las mediciones pendientes no se tocan.
  final VoidCallback? onSessionExpired;
  final Duration pauseBetweenBatches;

  Timer? _timer;
  bool _running = false;
  bool _pulling = false;
  bool _disposed = false;
  bool _hasInternet = false;
  bool _loggedIn = false;
  int _pending = 0;
  SyncCounts _counts = const SyncCounts();
  List<RejectedInfo> _rejectedList = const [];

  String? _message;
  bool _lastOk = true;
  DateTime? _lastRunAt;
  int _okTotal = 0;
  int _rejectedTotal = 0;
  DateTime? _nextAutoAt;
  int _failStreak = 0;

  bool get running => _running;
  bool get hasInternet => _hasInternet;
  bool get loggedIn => _loggedIn;
  int get pendingCount => _pending;
  SyncCounts get counts => _counts;
  List<RejectedInfo> get rejected => _rejectedList;
  String? get message => _message;
  bool get lastOk => _lastOk;
  DateTime? get lastRunAt => _lastRunAt;

  /// Mediciones enviadas en la sincronización en curso (o la última).
  int get sentThisRun => _okTotal + _rejectedTotal;

  String? get configError => _configCheck();

  /// Cuándo se intentará la próxima sincronización automática (null = en cuanto
  /// haya internet).
  DateTime? get nextAutoAt => _nextAutoAt;

  /// Empieza a vigilar la conexión: si hay internet, sesión iniciada y
  /// mediciones pendientes, sincroniza solo.
  Future<void> start() async {
    await refreshStatus();
    _timer ??= Timer.periodic(const Duration(seconds: 30), (_) => _tick());
  }

  Future<void> refreshStatus() async {
    try {
      _loggedIn = await _auth.hasSession();
      _hasInternet = await _probe.hasInternet();
      _pending = await _repo.pendingCount();
    } catch (e) {
      appLog('Error actualizando el estado de sincronización', e);
    }
    _notify();
  }

  Future<void> _tick() async {
    if (_running || _disposed) return;
    await refreshStatus();
    final due = _nextAutoAt == null || !_clock().isBefore(_nextAutoAt!);
    if (due && _loggedIn && _hasInternet && _pending > 0 && _configCheck() == null) {
      unawaited(syncNow());
    }
  }

  /// Conteos completos y mediciones rechazadas (para la pantalla).
  Future<void> refreshDetails() async {
    try {
      _counts = await _repo.counts();
      _pending = _counts.pending;
      _rejectedList = _counts.rejected > 0 ? await _repo.recentRejected() : const [];
    } catch (e) {
      appLog('Error leyendo conteos de sincronización', e);
    }
    _notify();
  }

  /// Sincroniza todo lo pendiente. Si ya hay una en curso, no hace nada.
  Future<void> syncNow() async {
    if (_running || _disposed) return;
    _running = true;
    var sessionEnded = false;
    _okTotal = 0;
    _rejectedTotal = 0;
    _lastOk = true;
    _message = null;
    _notify();

    try {
      final config = _configCheck();
      if (config != null) throw _Stop(config);

      if (!await _probe.hasInternet()) {
        _hasInternet = false;
        throw const _Stop('Sin conexión a internet. Tus mediciones siguen guardadas '
            'y se enviarán cuando haya conexión.');
      }
      _hasInternet = true;

      if (!await _auth.hasSession()) {
        _loggedIn = false;
        throw const _Stop('Inicia sesión para poder sincronizar.');
      }
      _loggedIn = true;

      final devices = await _repo.devicesWithPending();
      if (devices.isEmpty) {
        throw const _Stop('No hay mediciones pendientes.', ok: true);
      }
      for (final d in devices) {
        await _syncDevice(d);
      }

      _message = _okTotal == 0 && _rejectedTotal == 0
          ? 'No había mediciones válidas para enviar.'
          : 'Se sincronizaron $_okTotal mediciones'
              '${_rejectedTotal > 0 ? ' · $_rejectedTotal rechazadas' : ''}.';
    } on SessionExpiredException {
      _loggedIn = false;
      sessionEnded = true;
      _fail('La sesión venció. Inicia sesión otra vez para continuar.');
    } on NetworkUnavailable catch (e) {
      _fail('${networkErrorText(e.message)}'
          '${_okTotal > 0 ? ' Se enviaron $_okTotal mediciones antes del corte.' : ''}'
          ' No se perdió nada: lo pendiente se enviará después.');
    } on ApiException catch (e) {
      _fail(e.userMessage);
    } on _Stop catch (e) {
      _lastOk = e.ok;
      _message = e.message;
    } catch (e) {
      appLog('Error inesperado al sincronizar', e);
      _fail('Ocurrió un error al sincronizar. Las mediciones siguen pendientes.');
    } finally {
      _running = false;
      _lastRunAt = _clock();
      // Sin internet no hay que esperar: en cuanto vuelva la conexión (por
      // ejemplo, al regresar del cultivo al aula) se sincroniza sola. Si hay
      // internet pero falla, los reintentos automáticos se espacian cada vez
      // más (5, 10, 20 y 30 minutos como máximo).
      if (_lastOk) {
        _failStreak = 0;
      } else if (_hasInternet) {
        _failStreak++;
      }
      _nextAutoAt = !_hasInternet ? null : _clock().add(_autoDelay());
      await refreshDetails();
    }
    if (sessionEnded) onSessionExpired?.call();
  }

  Duration _autoDelay() {
    if (_lastOk) return const Duration(minutes: 2);
    final minutes = 5 * (1 << math.min(_failStreak - 1, 3));
    return Duration(minutes: math.min(minutes, 30));
  }

  void _fail(String message) {
    _lastOk = false;
    _message = message;
  }

  Future<void> _syncDevice(LocalDevice device) async {
    final sensorIds = await _ensureSensorIds(device);
    while (true) {
      final batch = await _repo.pendingBatch(device.id, limit: batchSize);
      if (batch.isEmpty) break;
      await _sendBatch(batch, sensorIds);
      if (batch.length < batchSize) break;
      await _delay(pauseBetweenBatches); // sin saturar al servidor
    }
  }

  /// Ids de los sensores del dispositivo en el servidor (se piden una sola
  /// vez y quedan guardados en el teléfono).
  Future<Map<EnvVariable, int>> _ensureSensorIds(LocalDevice device) async {
    final known = await _repo.serverSensorIds(device.id);
    if (known != null) return known;

    final sensors = await _api.sensorsByMac(device.mac);
    final mac = device.mac.toUpperCase();
    final found = <EnvVariable, RemoteSensor>{
      for (final s in sensors)
        if (s.mac == null || s.mac!.toUpperCase() == mac) s.variable: s,
    };
    if (found.length != EnvVariable.values.length) {
      throw _Stop('El servidor no tiene los sensores de temperatura y humedad '
          'del ESP32 ${device.mac}. Pide al administrador que lo registre.');
    }
    await _repo.saveSensorIds(device.id, found.values.toList());
    return {for (final e in found.entries) e.key: e.value.id};
  }

  /// Descarga del servidor las lecturas del período que el teléfono no tiene
  /// y las guarda en SQLite (ya marcadas como sincronizadas). Así el historial
  /// y los gráficos incluyen también lo que está en la base de datos central.
  /// Si falla, no pasa nada: el historial sigue mostrando lo del teléfono.
  Future<PullResult> pullHistory({required DateTime from, required DateTime to}) async {
    if (_running || _pulling || _disposed) return const PullResult(PullStatus.skipped);
    if (_configCheck() != null) return const PullResult(PullStatus.skipped);

    _pulling = true;
    var sessionEnded = false;
    PullResult failed(String message) =>
        PullResult(PullStatus.failed, message: message);

    try {
      if (!await _probe.hasInternet()) {
        _hasInternet = false;
        return const PullResult(PullStatus.offline);
      }
      _hasInternet = true;
      if (!await _auth.hasSession()) return const PullResult(PullStatus.skipped);

      final device = await _repo.activeDevice();
      if (device == null) return const PullResult(PullStatus.skipped);
      final ids = await _ensureSensorIds(device);

      final samples = <RemoteSample>[];
      var truncated = false;
      var requests = 0;
      for (final variable in EnvVariable.values) {
        final sensorId = ids[variable]!;
        for (var page = 1; page <= pullMaxPages; page++) {
          if (requests++ > 0) await _delay(pullPause);
          final RemotePage result;
          try {
            result = await _api.readings(
                sensorId: sensorId, from: from, to: to, page: page, limit: pullPageLimit);
          } on ApiException catch (e) {
            // Se indica el sensor para poder rastrear el problema en el servidor.
            throw ApiException(e.status, '${e.message} [sensor $sensorId]',
                requestId: e.requestId, retryAfterSeconds: e.retryAfterSeconds);
          }

          for (final r in result.items) {
            final value = r.value;
            if (!value.isFinite ||
                value < variable.absoluteMin ||
                value > variable.absoluteMax) {
              continue; // dato corrupto: no se guarda
            }
            final seconds = r.at.millisecondsSinceEpoch ~/ 1000;
            if (seconds <= 0) continue;
            samples.add(RemoteSample(
                variable: variable, epochSeconds: seconds, value: value));
          }
          if (page >= result.pages) break;
          if (page == pullMaxPages) truncated = true;
        }
      }

      final inserted = await _repo.importRemote(device.id, samples);
      if (inserted > 0) unawaited(refreshDetails());
      return PullResult(PullStatus.done, inserted: inserted, truncated: truncated);
    } on SessionExpiredException {
      sessionEnded = true;
      return failed('Tu sesión terminó.');
    } on NetworkUnavailable catch (e) {
      return failed(networkErrorText(e.message));
    } on ApiException catch (e) {
      return failed(e.userMessage);
    } on _Stop catch (e) {
      return failed(e.message);
    } catch (e) {
      appLog('Error descargando el historial', e);
      return failed('Ocurrió un error al consultar el servidor.');
    } finally {
      _pulling = false;
      if (sessionEnded) onSessionExpired?.call();
    }
  }

  Future<void> _sendBatch(
      List<PendingMeasurement> batch, Map<EnvVariable, int> sensorIds) async {
    final now = _clock().toUtc();
    final items = <SyncItem>[];
    final owners = <int>[]; // owners[i] = id de la medición dueña de items[i]
    final localRejected = <int, String>{};

    for (final m in batch) {
      final prepared = SyncMapper.prepare(m, sensorIds, now);
      if (prepared.rejection != null) {
        localRejected[m.id] = prepared.rejection!;
        continue;
      }
      for (final item in prepared.items) {
        items.add(item);
        owners.add(m.id);
      }
    }

    final remoteRejected = <int, String>{};
    if (items.isNotEmpty) {
      final results = await _sendWithRetry(items);
      for (final r in results) {
        if (r.state == RemoteState.rejected) {
          remoteRejected.putIfAbsent(
              owners[r.index], () => r.reason ?? 'Rechazada por el servidor');
        }
      }
    }

    // Aceptadas y duplicadas cuentan como sincronizadas.
    final rejected = {...localRejected, ...remoteRejected};
    final synced = [
      for (final m in batch)
        if (!rejected.containsKey(m.id)) m.id,
    ];
    await _repo.applyResults(synced: synced, rejected: rejected);

    _okTotal += synced.length;
    _rejectedTotal += rejected.length;
    _pending = math.max(0, _pending - batch.length);
    _notify();
  }

  Future<List<RemoteResult>> _sendWithRetry(List<SyncItem> items) async {
    for (var attempt = 0;; attempt++) {
      try {
        return await _api.syncReadings(items);
      } on ApiException catch (e) {
        if (e.status != 429 || attempt >= 3) rethrow;
        final seconds =
            (e.retryAfterSeconds ?? 5 * (1 << attempt)).clamp(1, 60).toInt();
        await _delay(Duration(seconds: seconds));
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
