import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import 'sensor_card.dart';

class SoilHumidityCard extends StatelessWidget {
  const SoilHumidityCard({super.key, required this.humidity});

  /// null = todavía no hay dato.
  final double? humidity;

  @override
  Widget build(BuildContext context) {
    final h = humidity;
    final fraction = h == null ? 0.0 : (h / 100).clamp(0.0, 1.0).toDouble();

    return SensorCard(
      icon: Icons.water_drop_outlined,
      title: 'Humedad Suelo',
      trailingIcon: Icons.sensors,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: h == null ? '--' : h.round().toString(),
                  style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800),
                ),
                const TextSpan(
                  text: '%',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            style: const TextStyle(color: AppColors.ink),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: fraction),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 13,
                backgroundColor: AppColors.track,
                valueColor: const AlwaysStoppedAnimation(AppColors.blue),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Seco',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
              Text('Húmedo',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}
