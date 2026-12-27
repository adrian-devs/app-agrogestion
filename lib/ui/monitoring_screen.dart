import 'package:flutter/material.dart';

import '../core/connection_status.dart';
import '../data/esp32/esp32_http_client.dart';
import '../data/local/measurement_repository.dart';
import '../data/local/app_database.dart';
import '../data/local/drift_alert_repository.dart';
import '../data/local/drift_measurement_repository.dart';
import '../data/local/drift_threshold_repository.dart';
import '../data/models/environmental_variable.dart';
import '../logic/alert_service.dart';
import '../logic/monitoring_controller.dart';
import '../logic/notification_service.dart';
import 'alerts_screen.dart';
import 'history_screen.dart';
import 'widgets/connection_banner.dart';
import 'widgets/connection_header.dart';
import 'widgets/soil_humidity_card.dart';
import 'widgets/storage_status.dart';
import 'widgets/temperature_card.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen>
    with WidgetsBindingObserver {
  late final AppDatabase _database;
  late final MeasurementRepository _repository;
  late final AlertService _alerts;
  late final MonitoringController _controller;
  late final NotificationService _notifications;
  int? _lastNotifiedAlertId;
  bool _inForeground = true;
  bool _serviceOn = false;

  @override
  void initState() {
    super.initState();
    _database = AppDatabase();
    _repository = DriftMeasurementRepository(_database);
    _alerts = AlertService(
      thresholds: DriftThresholdRepository(_database),
      alerts: DriftAlertRepository(_database),
    );
    _alerts.addListener(_onAlertsChanged);
    _alerts.refresh();
    _controller = MonitoringController(
      client: Esp32HttpClient(),
      repository: _repository,
      alerts: _alerts,
    );
    _notifications = NotificationService(onTap: _openAlerts);
    _notifications
        .init()
        .then((_) => _notifications.requestPermission());
    _controller.addListener(_syncBackgroundService);
    WidgetsBinding.instance.addObserver(this);
    _controller.connect();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_syncBackgroundService);
    _notifications.stopMonitoring();
    _controller.dispose();
    _alerts.removeListener(_onAlertsChanged);
    _alerts.dispose();
    _database.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _inForeground = true;
      _controller.resume();
    } else if (state == AppLifecycleState.paused) {
      _inForeground = false;
      // Con el servicio en segundo plano activo se sigue monitoreando;
      // si no, se pausa para ahorrar batería.
      if (!_serviceOn) _controller.pause();
    }
  }

  /// Aviso dentro de la app cuando se genera una alerta nueva.
  void _onAlertsChanged() {
    final alert = _alerts.latestAlert;
    if (!mounted || alert == null || alert.id == _lastNotifiedAlertId) return;
    _lastNotifiedAlertId = alert.id;

    // App en segundo plano: notificación del sistema (push local).
    if (!_inForeground) {
      _notifications.showAlert(alert);
      return;
    }

    final unit = alert.variable.unit;
    final bound = alert.anomaly == Anomaly.low ? 'mín.' : 'máx.';
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text('${alert.variable.label} fuera de rango: '
          '${alert.value.toStringAsFixed(1)} $unit '
          '($bound ${alert.limit.toStringAsFixed(1)} $unit)'),
      action: SnackBarAction(label: 'Ver', onPressed: _openAlerts),
    ));
  }

  /// Mantiene el monitoreo activo en segundo plano mientras hay conexión.
  void _syncBackgroundService() {
    final connected = _controller.status == ConnectionStatus.connected;
    if (connected && !_serviceOn) {
      _serviceOn = true;
      _notifications.startMonitoring().then((ok) {
        if (!ok) _serviceOn = false;
      });
    } else if (!connected && _serviceOn) {
      _serviceOn = false;
      _notifications.stopMonitoring();
    }
  }

  void _openAlerts() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AlertsScreen(service: _alerts)),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HistoryScreen(repository: _repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _alerts]),
      builder: (context, _) {
        final latest = _controller.latest;
        return Scaffold(
          body: Column(
            children: [
              ConnectionHeader(
                status: _controller.status,
                lastUpdate: latest?.dateTime,
                onHistory: _openHistory,
                onAlerts: _openAlerts,
                unreadAlerts: _alerts.unreadCount,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_controller.status != ConnectionStatus.connected) ...[
                      ConnectionBanner(
                        status: _controller.status,
                        message: _controller.message,
                        onRetry: _controller.connect,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TemperatureCard(temperature: latest?.temperature),
                    const SizedBox(height: 16),
                    SoilHumidityCard(humidity: latest?.soilHumidity),
                    const SizedBox(height: 16),
                    StorageStatus(
                      lastSavedAt: _controller.lastSavedAt,
                      error: _controller.storageError,
                      interval: _controller.saveInterval,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
