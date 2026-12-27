import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/connection_status.dart';

/// Aviso que aparece mientras no hay conexión con el ESP32.
class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({
    super.key,
    required this.status,
    required this.message,
    required this.onRetry,
  });

  final ConnectionStatus status;
  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final connecting = status == ConnectionStatus.connecting;
    final isError = status == ConnectionStatus.error;

    final title = connecting
        ? 'Conectando con el ESP32…'
        : isError
            ? 'No se pudo conectar'
            : 'Sin conexión con el ESP32';
    final body = connecting
        ? 'Buscando el dispositivo en la red Guanabana-ESP32.'
        : (message ?? 'Conéctate a la red Guanabana-ESP32 y vuelve a intentarlo.');
    final color = isError ? AppColors.red : AppColors.amber;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 4),
          Text(body,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          if (connecting)
            const LinearProgressIndicator(minHeight: 3)
          else
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: AppColors.green),
              child: const Text('Reintentar'),
            ),
        ],
      ),
    );
  }
}
