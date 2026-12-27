import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../logic/sync_service.dart';

/// Indicador de sincronización en el tablero. Al tocarlo abre la pantalla
/// de sincronización.
class SyncStatusLine extends StatelessWidget {
  const SyncStatusLine({super.key, required this.service, required this.onTap});

  final SyncService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final p = service.pendingCount;
        final IconData icon;
        final String text;
        final Color color;

        if (service.running) {
          icon = Icons.cloud_sync_outlined;
          text = 'Sincronizando…';
          color = AppColors.amber;
        } else if (p == 0) {
          icon = Icons.cloud_done_outlined;
          text = 'Sin mediciones pendientes de sincronizar';
          color = AppColors.green;
        } else if (service.hasInternet) {
          icon = Icons.cloud_upload_outlined;
          text = '$p ${p == 1 ? 'medición pendiente' : 'mediciones pendientes'} de sincronizar';
          color = AppColors.amber;
        } else {
          icon = Icons.cloud_off_outlined;
          text = '$p ${p == 1 ? 'pendiente' : 'pendientes'} · sin internet';
          color = AppColors.grey;
        }

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(text,
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                ),
                const Icon(Icons.chevron_right, size: 20, color: AppColors.textLight),
              ],
            ),
          ),
        );
      },
    );
  }
}
