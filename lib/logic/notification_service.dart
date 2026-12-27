import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/app_log.dart';

import '../data/models/environmental_alert.dart';
import '../data/models/environmental_variable.dart';

/// Notificaciones del sistema (Android) generadas en el propio teléfono.
/// No usan internet ni servidor, por eso funcionan en el campo sin señal.
///
/// También puede mantener un servicio en primer plano: mientras la app recibe
/// datos del ESP32, Android no la suspende al pasar a segundo plano o apagar
/// la pantalla, y las alertas se siguen generando.
class NotificationService {
  NotificationService({this.onTap});

  /// Se llama cuando el usuario toca una notificación.
  final VoidCallback? onTap;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool _monitoring = false;

  // Los ids de las alertas son pequeños; este queda aparte para el servicio.
  static const _monitorId = 2000000000;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_ready || !Platform.isAndroid) return; // solo Android
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (_) => onTap?.call(),
      );
      _ready = true;
    } catch (e) {
      appLog('No se pudieron iniciar las notificaciones', e);
    }
  }

  /// Android 13+ pide permiso para mostrar notificaciones. Se pide UNA sola
  /// vez; si el usuario lo rechaza, no se vuelve a insistir (puede activarlo
  /// desde los ajustes del teléfono).
  Future<void> requestPermission() async {
    if (!_ready) return;
    try {
      const storage = FlutterSecureStorage();
      if (await storage.read(key: 'agro_notif_asked') == '1') return;
      await storage.write(key: 'agro_notif_asked', value: '1');
      await _android?.requestNotificationsPermission();
    } catch (e) {
      appLog('Error pidiendo permiso de notificaciones', e);
    }
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  Future<void> showAlert(EnvironmentalAlert a) async {
    if (!_ready) return;

    final title = switch ((a.variable, a.anomaly)) {
      (EnvVariable.temperature, Anomaly.low) => 'Temperatura baja',
      (EnvVariable.temperature, Anomaly.high) => 'Temperatura elevada',
      (EnvVariable.humidity, Anomaly.low) => 'Humedad baja',
      (EnvVariable.humidity, Anomaly.high) => 'Humedad alta',
    };
    final unit = a.variable.unit;
    final bound = a.anomaly == Anomaly.low ? 'mín.' : 'máx.';
    final body = '${a.variable.label}: ${_num(a.value)} $unit '
        '($bound ${_num(a.limit)} $unit)';

    try {
      await _plugin.show(
        id: a.id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'alertas_ambientales',
            'Alertas ambientales',
            channelDescription: 'Avisos cuando una variable sale de su rango.',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: 'alertas',
      );
    } catch (e) {
      appLog('No se pudo mostrar la notificación', e);
    }
  }

  /// Inicia el servicio en primer plano (aviso permanente en la barra).
  /// Devuelve false si no se pudo iniciar.
  Future<bool> startMonitoring() async {
    if (!_ready || _monitoring) return _monitoring;
    try {
      await _android?.startForegroundService(
        id: _monitorId,
        title: 'agrogestion monitoreando',
        body: 'Recibiendo datos del ESP32 y vigilando los rangos.',
        notificationDetails: const AndroidNotificationDetails(
          'monitoreo',
          'Monitoreo en segundo plano',
          channelDescription: 'Aviso mientras la app recibe datos del ESP32.',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          onlyAlertOnce: true,
        ),
        startType: AndroidServiceStartType.startNotSticky,
        foregroundServiceTypes: {
          AndroidServiceForegroundType.foregroundServiceTypeConnectedDevice,
        },
      );
      _monitoring = true;
    } catch (e) {
      appLog('No se pudo iniciar el monitoreo en segundo plano', e);
    }
    return _monitoring;
  }

  Future<void> stopMonitoring() async {
    if (!_monitoring) return;
    _monitoring = false;
    try {
      await _android?.stopForegroundService();
    } catch (e) {
      appLog('No se pudo detener el monitoreo en segundo plano', e);
    }
  }
}
