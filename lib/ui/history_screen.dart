import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../data/local/history_repository.dart';
import '../data/models/environmental_variable.dart';
import '../data/models/sync_models.dart';
import '../logic/history_controller.dart';
import 'widgets/history_chart.dart';
import 'widgets/history_controls.dart';
import 'widgets/history_stats.dart';
import 'widgets/measurement_tile.dart';

/// Historial de datos: gráfico por variable, resumen del período, filtro por
/// fechas y lista de registros. Todo sale de SQLite (funciona sin internet).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.repository, this.pull});

  final HistoryRepository repository;

  /// Descarga del servidor las lecturas que el teléfono no tiene.
  final Future<PullResult> Function(DateTime from, DateTime to)? pull;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final HistoryController _c;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _c = HistoryController(widget.repository, pull: widget.pull)..init();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        _c.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _c.dispose();
    super.dispose();
  }

  String get _chartTitle {
    final name = _c.variable == EnvVariable.temperature ? 'Temperatura' : 'Humedad';
    return switch (_c.preset) {
      HistoryPreset.day => '$name (Últimas 24h)',
      HistoryPreset.week => '$name (Últimos 7 días)',
      HistoryPreset.month => '$name (Últimos 30 días)',
      null => '$name (${fmtDate(_c.from)} - ${fmtDate(_c.to)})',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: const Row(
          children: [
            Icon(Icons.history, size: 24),
            SizedBox(width: 10),
            Text('Historial de Datos',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) => RefreshIndicator(
          onRefresh: _c.refresh,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header()),
              _recordsList(),
              SliverToBoxAdapter(child: _footer()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final isTemp = _c.variable == EnvVariable.temperature;
    final unit = _c.variable.unit;
    final stats = _c.series.stats;
    final color = isTemp ? AppColors.green : AppColors.blue;
    final multiDay = _c.preset == HistoryPreset.week ||
        _c.preset == HistoryPreset.month ||
        (_c.preset == null &&
            DateTime(_c.to.year, _c.to.month, _c.to.day)
                .difference(DateTime(_c.from.year, _c.from.month, _c.from.day))
                .inDays >= 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PeriodSelector(selected: _c.preset, onSelect: _c.selectPreset),
          const SizedBox(height: 14),
          VariableChips(selected: _c.variable, onSelect: _c.selectVariable),
          const SizedBox(height: 14),
          DateRangeFilter(
            from: _c.from,
            to: _c.to,
            error: _c.rangeError,
            onStart: _c.setStart,
            onEnd: _c.setEnd,
          ),
          const SizedBox(height: 16),
          if (_c.pulling || _c.pullNote != null) ...[
            _PullBanner(
                pulling: _c.pulling, note: _c.pullNote, warning: _c.pullIsWarning),
            const SizedBox(height: 12),
          ],
          if (_c.error != null) ...[
            _ErrorBox(message: _c.error!, onRetry: _c.refresh),
            const SizedBox(height: 16),
          ],
          _ChartCard(
            title: _chartTitle,
            icon: isTemp ? Icons.cloud_outlined : Icons.water_drop_outlined,
            loading: _c.loading,
            noDevice: !_c.hasDevice && !_c.loading,
            child: _c.series.points.isEmpty
                ? null
                : HistoryChart(
                    points: _c.series.points, color: color, unit: unit),
          ),
          const SizedBox(height: 16),
          AverageCard(
            label: _c.preset == HistoryPreset.day ? 'Promedio Diario' : 'Promedio del período',
            stats: stats,
            unit: unit,
          ),
          const SizedBox(height: 12),
          MinMaxCards(stats: stats, unit: unit, showDate: multiDay),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text('Registros',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
              ),
              Text('${_c.total} ${_c.total == 1 ? 'registro' : 'registros'}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _recordsList() {
    final items = _c.items;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, i) => MeasurementTile(items[i]),
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _footer() {
    Widget content;
    if (_c.loading && _c.items.isEmpty) {
      content = const CircularProgressIndicator(strokeWidth: 2);
    } else if (_c.loadingMore) {
      content = const CircularProgressIndicator(strokeWidth: 2);
    } else if (_c.moreError) {
      content = TextButton(
        onPressed: _c.loadMore,
        child: const Text('No se pudo cargar más. Reintentar'),
      );
    } else if (_c.items.isEmpty && !_c.loading) {
      content = Text(
        !_c.hasDevice
            ? 'Aún no hay mediciones guardadas.\nConéctate al ESP32 para empezar a registrar datos.'
            : 'No hay mediciones en este período.',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
      );
    } else {
      content = const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(child: content),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.icon,
    required this.loading,
    required this.noDevice,
    required this.child,
  });

  final String title;
  final IconData icon;
  final bool loading;
  final bool noDevice;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
              ),
              Icon(icon, size: 20, color: AppColors.ink),
            ],
          ),
          const SizedBox(height: 12),
          if (child != null)
            child!
          else
            SizedBox(
              height: 180,
              child: Center(
                child: loading
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : Text(
                        noDevice
                            ? 'Sin mediciones guardadas todavía.'
                            : 'Sin mediciones en este período.',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textMuted),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

class _PullBanner extends StatelessWidget {
  const _PullBanner({required this.pulling, required this.note, required this.warning});

  final bool pulling;
  final String? note;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final color = warning ? AppColors.amber : AppColors.textMuted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: warning ? const Color(0xFFFFF4D6) : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (pulling)
            const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2))
          else
            Icon(warning ? Icons.cloud_off_outlined : Icons.cloud_download_outlined,
                size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              pulling ? 'Consultando el servidor…' : (note ?? ''),
              style: TextStyle(fontSize: 12, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
