import 'package:flutter/material.dart';

import '../core/connection_status.dart';
import '../data/esp32/esp32_http_client.dart';
import '../data/local/app_database.dart';
import '../data/local/drift_alert_repository.dart';
import '../data/local/drift_history_repository.dart';
import '../data/local/drift_measurement_repository.dart';
import '../data/local/drift_sync_repository.dart';
import '../data/local/drift_threshold_repository.dart';
import '../data/models/environmental_variable.dart';
import '../data/remote/auth_service.dart';
import '../data/remote/http_gateway.dart';
import '../data/remote/monitoring_api.dart';
import '../logic/alert_service.dart';
import '../logic/monitoring_controller.dart';
import '../logic/notification_service.dart';
import '../logic/session_controller.dart';
import '../logic/sync_service.dart';
import 'alerts_screen.dart';
import 'auth/change_password_screen.dart';
import 'dashboard_page.dart';
import 'history_screen.dart';
import 'sync_screen.dart';
import 'widgets/app_bottom_bar.dart';
import 'widgets/connection_header.dart';

/// Pantalla principal con la barra inferior (Dashboard, Historial, Alertas).
/// Aquí vive todo lo que debe seguir funcionando mientras se cambia de
/// pestaña: recepción del ESP32, guardado, alertas y sincronización.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.session,
    required this.auth,
    required this.gateway,
  });

  final SessionController session;
  final AuthService auth;
  final HttpGateway gateway;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  late final AppDatabase _database;
  late final AlertService _alerts;
  late final MonitoringController _controller;
  late final NotificationService _notifications;
  late final SyncService _sync;
  int _tab = 0;
  int? _lastNotifiedAlertId;
  bool _inForeground = true;
  bool _serviceOn = false;

  @override
  void initState() {
    super.initState();
    _database = AppDatabase();
    _alerts = AlertService(
      thresholds: DriftThresholdRepository(_database),
      alerts: DriftAlertRepository(_database),
      // El servicio también comprueba el permiso (no solo la pantalla).
      canEditThresholds: () => widget.session.canEditThresholds,
    );
    _alerts.addListener(_onAlertsChanged);
    _alerts.refresh();
    _controller = MonitoringController(
      client: Esp32HttpClient(),
      repository: DriftMeasurementRepository(_database),
      alerts: _alerts,
    );
    _notifications = NotificationService(onTap: () => _select(2));
    _notifications.init().then((_) => _notifications.requestPermission());
    _controller.addListener(_syncBackgroundService);

    // Sincronización con el servidor (solo trabaja cuando hay internet).
    _sync = SyncService(
      repo: DriftSyncRepository(_database),
      api: MonitoringApi(http: widget.gateway, auth: widget.auth),
      auth: widget.auth,
      probe: widget.gateway,
      onSessionExpired: () => widget.session
          .expire('Tu sesión terminó. Inicia sesión de nuevo para sincronizar.'),
    )..start();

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
    _sync.dispose();
    _alerts.dispose();
    _database.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _inForeground = true;
      _controller.resume();
      widget.session.refreshProfile(); // permisos al día cuando hay internet
    } else if (state == AppLifecycleState.paused) {
      _inForeground = false;
      // Con el servicio en segundo plano activo se sigue monitoreando;
      // si no, se pausa para ahorrar batería.
      if (!_serviceOn) _controller.pause();
    }
  }

  void _select(int index) {
    if (mounted && index != _tab) setState(() => _tab = index);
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
      action: SnackBarAction(label: 'Ver', onPressed: () => _select(2)),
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

  void _openSync() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SyncScreen(service: _sync)),
    );
  }

  Future<void> _onAccountAction(AccountAction action) async {
    switch (action) {
      case AccountAction.changePassword:
        await Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => ChangePasswordScreen(session: widget.session)),
        );
      case AccountAction.logout:
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cerrar sesión'),
            content: const Text(
                'Las mediciones guardadas en el teléfono se conservan. Para volver '
                'a entrar necesitarás conexión a internet.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar')),
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Cerrar sesión')),
            ],
          ),
        );
        if (confirm == true) await widget.session.logout();
    }
  }

  Widget _page() {
    return switch (_tab) {
      0 => DashboardPage(
          controller: _controller,
          alerts: _alerts,
          sync: _sync,
          profile: widget.session.profile,
          onAccountAction: _onAccountAction,
          onOpenSync: _openSync,
        ),
      1 => HistoryScreen(
          key: const ValueKey('history'),
          repository: DriftHistoryRepository(_database),
          pull: (from, to) => _sync.pullHistory(from: from, to: to),
        ),
      _ => AlertsScreen(
          key: const ValueKey('alerts'),
          service: _alerts,
          canEditThresholds: widget.session.canEditThresholds,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _page(),
      bottomNavigationBar: ListenableBuilder(
        listenable: _alerts,
        builder: (context, _) => AppBottomBar(
          index: _tab,
          onSelect: _select,
          unreadAlerts: _alerts.unreadCount,
        ),
      ),
    );
  }
}
