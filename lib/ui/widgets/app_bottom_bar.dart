import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// Barra de navegación inferior: Dashboard, Historial y Alertas.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.index,
    required this.onSelect,
    this.unreadAlerts = 0,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final int unreadAlerts;

  static const _selectedBackground = Color(0xFFA7F3A8);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              _Item(
                label: 'Dashboard',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                selected: index == 0,
                onTap: () => onSelect(0),
              ),
              _Item(
                label: 'Historial',
                icon: Icons.insert_chart_outlined,
                selectedIcon: Icons.insert_chart,
                selected: index == 1,
                onTap: () => onSelect(1),
              ),
              _Item(
                label: 'Alertas',
                icon: Icons.notifications_none,
                selectedIcon: Icons.notifications,
                selected: index == 2,
                badge: unreadAlerts,
                onTap: () => onSelect(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.green : AppColors.ink;
    Widget iconWidget = Icon(selected ? selectedIcon : icon, size: 24, color: color);
    if (badge > 0) {
      iconWidget = Badge(
        label: Text(badge > 99 ? '99+' : '$badge'),
        child: iconWidget,
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppBottomBar._selectedBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              const SizedBox(height: 3),
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
