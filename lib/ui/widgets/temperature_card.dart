import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import 'ring_painter.dart';
import 'sensor_card.dart';

class TemperatureCard extends StatelessWidget {
  const TemperatureCard({super.key, required this.temperature});

  /// null = todavía no hay dato.
  final double? temperature;

  // Escala visual del anillo (no son rangos de alerta: eso es de otro sprint).
  static const double _scaleMin = 0;
  static const double _scaleMax = 50;

  @override
  Widget build(BuildContext context) {
    final t = temperature;
    final fraction = t == null
        ? 0.0
        : ((t - _scaleMin) / (_scaleMax - _scaleMin)).clamp(0.0, 1.0).toDouble();
    final parts = t?.toStringAsFixed(1).split('.');

    return SensorCard(
      icon: Icons.thermostat,
      title: 'Temperatura',
      trailingIcon: Icons.cloud_outlined,
      child: SizedBox(
        width: 108,
        height: 108,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: fraction),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => CustomPaint(
            painter: RingPainter(
              progress: value,
              color: AppColors.green,
              strokeWidth: 12,
            ),
            child: child,
          ),
          child: Center(
            child: Text.rich(
              parts == null
                  ? const TextSpan(
                      text: '--',
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                    )
                  : TextSpan(
                      children: [
                        TextSpan(
                          text: parts[0],
                          style: const TextStyle(
                              fontSize: 42, fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text: '.${parts[1]}°',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
              style: const TextStyle(color: AppColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
