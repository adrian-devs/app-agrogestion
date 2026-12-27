import 'dart:async';

import 'package:flutter/foundation.dart';
import '../core/app_log.dart';

import '../core/connection_status.dart';
import '../data/esp32/esp32_client.dart';
import '../data/esp32/measurement_parser.dart';
import '../data/local/measurement_repository.dart';
import '../data/models/environmental_measurement.dart';
import 'alert_service.dart';

/// Conecta con el ESP32, consulta las mediciones cada cierto tiempo, las
/// muestra y las guarda en SQLite.
class MonitoringController extends ChangeNotifier {
  MonitoringController({
    required Esp32Client client,
    required MeasurementRepository repository,
    this.pollInterval = const Duration(seconds: 5),
    this.saveInterval = const Duration(seconds: 60),
    this.retryEvery = const Duration(seconds: 15),
    this.staleAfter = const Duration(seconds: 20),
    AlertService? alerts,
  })  : _client = client,
        _repository = repository,
        _alerts = alerts;

  final Esp32Client _client;
  final MeasurementRepository _repository;

  /// Validación de rangos y alertas (opcional).
  final AlertService? _alerts;

  /// Igual al muestreo del ESP32 (5 s): consultar más seguido no aporta datos.
  final Duration pollInterval;

  /// Cada cuánto se guarda una medición. La pantalla muestra todas las
  /// lecturas; el historial solo guarda una por intervalo (ahorra
  /// almacenamiento y batería).
  final Duration saveInterval;

  /// Cada cuánto se busca al ESP32 de nuevo mientras está desconectado.
  final Duration retryEvery;

  /// Si pasa este tiempo sin una lectura nueva, el último valor ya no se
  /// considera actual.
  final Duration staleAfter;

  static const _maxFailures = 3;

  ConnectionStatus _status = ConnectionStatus.disconnected;
  EnvironmentalMeasurement? _latest;
  String? _message;
  Timer? _timer;
  Timer? _retryTimer;
  bool _paused = false;
  int _failures = 0;
  int? _lastSeq;
  bool _polling = false;
  bool _disposed = false;

  String? _mac;
  int? _deviceId;
  DateTime? _lastSaveAttempt;
  DateTime? _lastSavedAt;
  String? _storageError;

  ConnectionStatus get status => _status;
  EnvironmentalMeasurement? get latest => _latest;
  String? get message => _message;

  /// Hora en que se guardó la última medición (null si aún no se guardó).
  DateTime? get lastSavedAt => _lastSavedAt;

  /// Mensaje si falló el almacenamiento local (no afecta la pantalla en vivo).
  String? get storageError => _storageError;

  /// true si el valor mostrado NO es una lectura actual: se perdió la conexión
  /// con el ESP32 o hace tiempo que no llega una medición nueva. Evita
  /// presentar un dato viejo como si fuera de ahora.
  bool get isStale {
    final last = _latest;
    if (last == null) return false;
    if (_status != ConnectionStatus.connected) return true;
    return DateTime.now().difference(last.dateTime) > staleAfter;
  }

  /// Busca al ESP32 y, si responde, inicia la consulta periódica.
  ///
  /// [silent] = reintento automático: no muestra "Conectando…" cada vez.
  Future<void> connect({bool silent = false}) async {
    // Una sola conexión a la vez: evita sondeos duplicados al ESP32.
    if (_connecting || _disposed) return;
    _connecting = true;
    try {
      await _connect(silent: silent);
    } finally {
      _connecting = false;
    }
  }

  bool _connecting = false;

  Future<void> _connect({required bool silent}) async {
    _stopTimer();
    _cancelRetry();
    _failures = 0;
    _lastSeq = null;
    _lastSaveAttempt = null;
    if (!silent) _update(ConnectionStatus.connecting);

    final DeviceInfo info;
    try {
      info = MeasurementParser.parseDeviceInfo(await _client.getStatus());
    } on Esp32Exception catch (e) {
      if (e.kind == Esp32ErrorKind.unreachable) {
        if (!silent || _status != ConnectionStatus.disconnected) {
          _update(ConnectionStatus.disconnected,
              message: 'No se encontró el ESP32. Conéctate a la red '
                  'Guanabana-ESP32 e inténtalo de nuevo.');
        }
        _scheduleRetry(); // si el estudiante se conecta al ESP32, entra solo
      } else {
        _update(ConnectionStatus.error, message: e.message);
      }
      return;
    }

    _mac = info.mac;
    _update(ConnectionStatus.connected);
    await _prepareStorage();
    await _poll();
    if (_status == ConnectionStatus.connected && !_disposed) _startTimer();
  }

  /// La app pasa a segundo plano: se deja de consultar para ahorrar batería.
  void pause() {
    _paused = true;
    _stopTimer();
    _cancelRetry();
  }

  void resume() {
    _paused = false;
    if (_status == ConnectionStatus.connected && _timer == null) {
      _poll();
      _startTimer();
    } else if (_status == ConnectionStatus.disconnected) {
      connect(silent: true); // vuelve a buscar al ESP32 al regresar a la app
    }
  }

  void _scheduleRetry() {
    if (_paused || _disposed) return;
    _retryTimer?.cancel();
    _retryTimer = Timer(retryEvery, () {
      if (!_disposed && !_paused && _status == ConnectionStatus.disconnected) {
        connect(silent: true);
      }
    });
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => _poll());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _prepareStorage() async {
    final mac = _mac;
    if (mac == null) return;
    try {
      _deviceId = await _repository.ensureDevice(mac);
      await _alerts?.attachDevice(_deviceId!);
      _storageError = null;
    } catch (e) {
      _deviceId = null;
      _storageError = 'No se pudo preparar el almacenamiento del teléfono.';
      appLog('Error preparando SQLite', e);
    }
  }

  Future<void> _poll() async {
    if (_polling || _disposed) return;
    _polling = true;
    try {
      final parsed =
          MeasurementParser.parseMeasurement(await _client.getMeasurement());
      _failures = 0;
      final isNew = parsed.seq != _lastSeq;
      if (isNew) {
        _lastSeq = parsed.seq;
        _latest = parsed.measurement;
        _alerts?.evaluate(parsed.measurement); // no interrumpe nada
      }
      _update(ConnectionStatus.connected); // la pantalla no espera a SQLite
      if (isNew) await _saveIfDue(parsed.seq, parsed.measurement);
    } on Esp32Exception catch (e) {
      switch (e.kind) {
        case Esp32ErrorKind.unreachable:
          if (++_failures >= _maxFailures) {
            _stopTimer();
            _update(ConnectionStatus.disconnected,
                message: 'Se perdió la conexión con el ESP32.');
            _scheduleRetry();
          }
        case Esp32ErrorKind.notReady:
          break; // normal justo después de encender
        case Esp32ErrorKind.invalidData:
          appLog('Medición descartada', e.message);
      }
    } finally {
      _polling = false;
    }
  }

  /// Guarda la medición si ya pasó el intervalo. Un fallo de SQLite se informa
  /// pero nunca interrumpe la lectura en vivo.
  Future<void> _saveIfDue(int seq, EnvironmentalMeasurement m) async {
    final last = _lastSaveAttempt;
    if (last != null && m.dateTime.difference(last) < saveInterval) return;
    _lastSaveAttempt = m.dateTime;

    try {
      if (_deviceId == null) await _prepareStorage();
      final id = _deviceId;
      if (id == null) return;

      final saved = await _repository.save(id, m, seq: seq);
      if (saved) _lastSavedAt = m.dateTime;
      _storageError = null;
    } catch (e) {
      _storageError = 'No se pudo guardar la medición en el teléfono.';
      appLog('Error guardando en SQLite', e);
    }
    if (!_disposed) notifyListeners();
  }

  void _update(ConnectionStatus status, {String? message}) {
    _status = status;
    _message = message;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimer();
    _cancelRetry();
    _client.close();
    super.dispose();
  }
}
