import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../data/models/environmental_variable.dart';
import '../../logic/history_controller.dart';

/// Selector Día / Semana / Mes. Con un rango de fechas propio no hay ninguno
/// seleccionado.
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({super.key, required this.selected, required this.onSelect});

  final HistoryPreset? selected;
  final ValueChanged<HistoryPreset> onSelect;

  static const _labels = {
    HistoryPreset.day: 'Día',
    HistoryPreset.week: 'Semana',
    HistoryPreset.month: 'Mes',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E9ED),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final p in HistoryPreset.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(p),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: selected == p ? AppColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    _labels[p]!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          selected == p ? FontWeight.w700 : FontWeight.w500,
                      color: selected == p ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Chips Temperatura / Humedad (la luminosidad ya no se usa).
class VariableChips extends StatelessWidget {
  const VariableChips({super.key, required this.selected, required this.onSelect});

  final EnvVariable selected;
  final ValueChanged<EnvVariable> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          icon: Icons.thermostat,
          label: 'Temperatura',
          active: selected == EnvVariable.temperature,
          activeBackground: const Color(0xFFA7F3A8),
          activeColor: AppColors.green,
          onTap: () => onSelect(EnvVariable.temperature),
        ),
        const SizedBox(width: 10),
        _Chip(
          icon: Icons.water_drop_outlined,
          label: 'Humedad',
          active: selected == EnvVariable.humidity,
          activeBackground: const Color(0xFFD3E4FF),
          activeColor: const Color(0xFF1D4ED8),
          onTap: () => onSelect(EnvVariable.humidity),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeBackground,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeBackground;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? activeBackground : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: active ? activeColor : const Color(0xFFD5D9DE), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: active ? activeColor : AppColors.ink),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: active ? activeColor : AppColors.ink)),
          ],
        ),
      ),
    );
  }
}

/// Fecha inicial y final con selector de fechas, y el aviso si no son válidas.
class DateRangeFilter extends StatelessWidget {
  const DateRangeFilter({
    super.key,
    required this.from,
    required this.to,
    required this.error,
    required this.onStart,
    required this.onEnd,
  });

  final DateTime from;
  final DateTime to;
  final String? error;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<DateTime> onEnd;

  Future<void> _pick(BuildContext context, DateTime current,
      ValueChanged<DateTime> onPicked) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _DateField(
                label: 'Desde',
                date: from,
                onTap: () => _pick(context, from, onStart),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DateField(
                label: 'Hasta',
                date: to,
                onTap: () => _pick(context, to, onEnd),
              ),
            ),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.error_outline, size: 16, color: AppColors.red),
              const SizedBox(width: 6),
              Expanded(
                child: Text(error!,
                    style: const TextStyle(fontSize: 12, color: AppColors.red)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.date, required this.onTap});

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 18, color: AppColors.ink),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                  Text(fmtDate(date),
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
