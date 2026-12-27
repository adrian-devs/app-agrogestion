import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/connection_status.dart';
import '../core/time_ago.dart';
import '../data/models/user_profile.dart';
import '../logic/alert_service.dart';
import '../logic/monitoring_controller.dart';
import '../logic/sync_service.dart';
import 'widgets/connection_banner.dart';
import 'widgets/connection_header.dart';
import 'widgets/soil_humidity_card.dart';
import 'widgets/storage_status.dart';
import 'widgets/sync_status_line.dart';
import 'widgets/temperature_card.dart';

/// Pestaña "Dashboard": valores en vivo del ESP32, estado del guardado y de
/// la sincronización.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.controller,
    required this.alerts,
    required this.sync,
    required this.profile,
    required this.onAccountAction,
    required this.onOpenSync,
  });

  final MonitoringController controller;
  final AlertService alerts;
  final SyncService sync;
  final UserProfile? profile;
  final ValueChanged<AccountAction> onAccountAction;
  final VoidCallback onOpenSync;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, alerts]),
      builder: (context, _) {
        final latest = controller.latest;
        final stale = controller.isStale;
        return Column(
          children: [
            ConnectionHeader(
              status: controller.status,
              lastUpdate: latest?.dateTime,
              profile: profile,
              onAccountAction: onAccountAction,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (controller.status != ConnectionStatus.connected) ...[
                    ConnectionBanner(
                      status: controller.status,
                      message: controller.message,
                      onRetry: controller.connect,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (stale && latest != null) ...[
                    _StaleNotice(lastAt: latest.dateTime),
                    const SizedBox(height: 16),
                  ],
                  // Un dato viejo se muestra atenuado: no es una lectura actual.
                  Opacity(
                    opacity: stale ? 0.45 : 1,
                    child: TemperatureCard(temperature: latest?.temperature),
                  ),
                  const SizedBox(height: 16),
                  Opacity(
                    opacity: stale ? 0.45 : 1,
                    child: SoilHumidityCard(humidity: latest?.soilHumidity),
                  ),
                  const SizedBox(height: 16),
                  StorageStatus(
                    lastSavedAt: controller.lastSavedAt,
                    error: controller.storageError,
                    interval: controller.saveInterval,
                  ),
                  const SizedBox(height: 12),
                  SyncStatusLine(service: sync, onTap: onOpenSync),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StaleNotice extends StatelessWidget {
  const _StaleNotice({required this.lastAt});

  final DateTime lastAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.history_toggle_off, size: 18, color: AppColors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sin lectura reciente del ESP32. Se muestra el último dato '
              '(${timeAgo(lastAt)}), no una medición actual.',
              style: const TextStyle(fontSize: 13, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
