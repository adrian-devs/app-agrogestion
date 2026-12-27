import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../data/models/history_models.dart';

/// Tarjeta "Promedio" del período.
class AverageCard extends StatelessWidget {
  const AverageCard({
    super.key,
    required this.label,
    required this.stats,
    required this.unit,
  });

  final String label;
  final HistoryStats? stats;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final s = stats;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: _cardDecoration,
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: s == null ? '--' : fmtValue(s.average),
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            style: const TextStyle(color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

/// Tarjetas Máximo y Mínimo con la hora en que ocurrieron.
class MinMaxCards extends StatelessWidget {
  const MinMaxCards({
    super.key,
    required this.stats,
    required this.unit,
    required this.showDate,
  });

  final HistoryStats? stats;
  final String unit;

  /// true cuando el período abarca varios días: se muestra también la fecha.
  final bool showDate;

  String _when(DateTime t) =>
      showDate ? fmtShortDateTime(t) : '${fmtTime(t)} hrs';

  @override
  Widget build(BuildContext context) {
    final s = stats;
    return Row(
      children: [
        Expanded(
          child: _ExtremeCard(
            icon: Icons.arrow_upward,
            iconColor: AppColors.red,
            label: 'Máximo',
            value: s == null ? '--' : fmtValue(s.max),
            unit: unit,
            when: s == null ? '' : _when(s.maxAt),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ExtremeCard(
            icon: Icons.arrow_downward,
            iconColor: AppColors.green,
            label: 'Mínimo',
            value: s == null ? '--' : fmtValue(s.min),
            unit: unit,
            when: s == null ? '' : _when(s.minAt),
          ),
        ),
      ],
    );
  }
}

class _ExtremeCard extends StatelessWidget {
  const _ExtremeCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
    required this.when,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;
  final String when;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: _cardDecoration,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 4),
              Text(label,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            style: const TextStyle(color: AppColors.ink),
          ),
          const SizedBox(height: 4),
          Text(when,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight)),
        ],
      ),
    );
  }
}

final _cardDecoration = BoxDecoration(
  color: AppColors.card,
  borderRadius: BorderRadius.circular(18),
  boxShadow: const [
    BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
  ],
);
