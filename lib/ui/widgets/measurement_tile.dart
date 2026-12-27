import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../data/models/environmental_measurement.dart';

/// Una fila del historial: fecha y hora, temperatura y humedad.
class MeasurementTile extends StatelessWidget {
  const MeasurementTile(this.m, {super.key});

  final EnvironmentalMeasurement m;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fmtDate(m.dateTime),
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
                const SizedBox(height: 2),
                Text(fmtTimeSeconds(m.dateTime),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          _Value(
            icon: Icons.thermostat,
            text: m.temperature == null ? '--' : '${fmtValue(m.temperature!)} °C',
          ),
          const SizedBox(width: 16),
          _Value(
            icon: Icons.water_drop_outlined,
            text: m.soilHumidity == null ? '--' : '${fmtValue(m.soilHumidity!)} %',
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.ink)),
      ],
    );
  }
}
