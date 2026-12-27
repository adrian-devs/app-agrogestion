import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/time_ago.dart';

/// Línea discreta que confirma (o avisa) el guardado en el teléfono.
class StorageStatus extends StatelessWidget {
  const StorageStatus({
    super.key,
    required this.lastSavedAt,
    required this.error,
    required this.interval,
  });

  final DateTime? lastSavedAt;
  final String? error;
  final Duration interval;

  @override
  Widget build(BuildContext context) {
    final String text;
    final Color color;
    final IconData icon;

    if (error != null) {
      text = error!;
      color = AppColors.red;
      icon = Icons.error_outline;
    } else if (lastSavedAt != null) {
      final every = interval.inSeconds >= 60
          ? '${interval.inMinutes} min'
          : '${interval.inSeconds} s';
      text = 'Guardado en el teléfono ${timeAgo(lastSavedAt!)} · cada $every';
      color = AppColors.textMuted;
      icon = Icons.save_outlined;
    } else {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: TextStyle(fontSize: 12, color: color)),
        ),
      ],
    );
  }
}
