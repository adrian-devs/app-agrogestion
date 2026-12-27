import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../logic/alert_service.dart';
import 'widgets/notifications_tab.dart';
import 'widgets/thresholds_tab.dart';

/// Gestión de alertas.
///
/// - Docente (o administrador): pestañas "Notificaciones" y "Umbrales".
/// - Estudiante: solo las notificaciones. La configuración de umbrales ni
///   siquiera se construye, así que no hay forma de abrirla desde la pantalla.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({
    super.key,
    required this.service,
    // Quién puede ver y modificar los umbrales lo decide la sesión (rol del
    // usuario). Por seguridad, si no se indica, no se muestran.
    this.canEditThresholds = false,
  });

  final AlertService service;
  final bool canEditThresholds;

  PreferredSizeWidget _appBar({required bool withTabs}) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 84,
      titleSpacing: withTabs ? 0 : 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gestión de Alertas',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            withTabs
                ? 'Monitoreo y calibración de sensores en tiempo real.'
                : 'Avisos del cultivo en tiempo real.',
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted),
          ),
        ],
      ),
      bottom: withTabs
          ? const TabBar(
              labelColor: AppColors.ink,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.green,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: [
                Tab(text: 'Notificaciones'),
                Tab(text: 'Umbrales'),
              ],
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Estudiante: solo notificaciones, sin pestañas.
    if (!canEditThresholds) {
      return Scaffold(
        appBar: _appBar(withTabs: false),
        body: NotificationsTab(service: service),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _appBar(withTabs: true),
        body: TabBarView(
          children: [
            NotificationsTab(service: service),
            ThresholdsTab(service: service, canEdit: true),
          ],
        ),
      ),
    );
  }
}
