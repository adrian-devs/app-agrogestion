import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../data/models/environmental_alert.dart';
import '../../data/models/environmental_variable.dart';
import '../../logic/alert_service.dart';

String _fmtNum(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

String _two(int n) => n.toString().padLeft(2, '0');

String _hhmm(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// "10:30" si es de hoy; "25/10 10:30" si es de otro día.
String _when(DateTime d) {
  final now = DateTime.now();
  final today = d.year == now.year && d.month == now.month && d.day == now.day;
  return today ? _hhmm(d) : '${_two(d.day)}/${_two(d.month)} ${_hhmm(d)}';
}

/// Lista de alertas generadas, de la más reciente a la más antigua.
/// Lee SQLite por páginas y se actualiza sola cuando aparece una alerta.
class NotificationsTab extends StatefulWidget {
  const NotificationsTab({super.key, required this.service});

  final AlertService service;

  @override
  State<NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  static const _pageSize = 30;

  final _scroll = ScrollController();
  final List<EnvironmentalAlert> _items = [];
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  int _seenVersion = -1;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    widget.service.addListener(_onService);
    _reload();
  }

  @override
  void dispose() {
    widget.service.removeListener(_onService);
    _scroll.dispose();
    super.dispose();
  }

  void _onService() {
    if (!_loading && widget.service.version != _seenVersion) _reload();
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _reload() async {
    _seenVersion = widget.service.version;
    _items.clear();
    _hasMore = true;
    _error = null;
    await _loadMore();
    // Al ver la lista, las alertas quedan como leídas.
    if (mounted && _error == null) widget.service.markAllRead();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.service.alertsPage(
        limit: _pageSize,
        beforeId: _items.isEmpty ? null : _items.last.id,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(page);
        _hasMore = page.length == _pageSize;
        _loading = false;
      });
      // Llegó algo nuevo mientras se leía: se vuelve a cargar.
      if (widget.service.version != _seenVersion) _reload();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudieron leer las alertas guardadas.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty && _error != null) {
      return _Message(
        icon: Icons.error_outline,
        text: _error!,
        action: FilledButton(
          onPressed: _reload,
          style: FilledButton.styleFrom(backgroundColor: AppColors.green),
          child: const Text('Reintentar'),
        ),
      );
    }
    if (_items.isEmpty) {
      return const _Message(
        icon: Icons.notifications_none,
        text: 'No hay alertas registradas.\n'
            'Cuando una medición salga de los rangos configurados, '
            'aparecerá aquí.',
      );
    }

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.all(20),
        itemCount: _items.length + 1,
        itemBuilder: (context, i) {
          if (i == _items.length) {
            if (_loading) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }
            if (_error != null) {
              return TextButton(
                onPressed: _loadMore,
                child: const Text('No se pudo cargar más. Reintentar'),
              );
            }
            return const SizedBox.shrink();
          }
          return _AlertTile(_items[i]);
        },
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile(this.alert);

  final EnvironmentalAlert alert;

  String get _title => switch ((alert.variable, alert.anomaly)) {
        (EnvVariable.temperature, Anomaly.low) => 'Temperatura baja',
        (EnvVariable.temperature, Anomaly.high) => 'Temperatura elevada',
        (EnvVariable.humidity, Anomaly.low) => 'Humedad baja',
        (EnvVariable.humidity, Anomaly.high) => 'Humedad alta',
      };

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final unit = a.variable.unit;
    final bound = a.anomaly == Anomaly.low ? 'mín.' : 'máx.';
    final detail = '${a.variable.label} registró ${_fmtNum(a.value)} $unit '
        '($bound ${_fmtNum(a.limit)} $unit)';
    final status = a.isActive
        ? 'Vigente'
        : 'Normalizada a las ${_hhmm(a.resolvedAt!)}';

    final active = a.isActive;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? const Color(0xFFFFD9D6) : const Color(0xFFB5F0D4),
            ),
            child: Icon(
              active ? Icons.error : Icons.check_circle_outline,
              color: active ? AppColors.red : AppColors.green,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        _title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: active ? AppColors.red : AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(_when(a.detectedAt),
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(detail,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(status,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: active ? AppColors.red : AppColors.green)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.textLight),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
