import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../core/time_ago.dart';
import '../logic/sync_service.dart';

/// Estado de la sincronización con la base de datos central.
class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key, required this.service});

  final SyncService service;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  @override
  void initState() {
    super.initState();
    widget.service
      ..refreshStatus()
      ..refreshDetails();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: const Row(
          children: [
            Icon(Icons.cloud_sync_outlined, size: 24),
            SizedBox(width: 10),
            Text('Sincronización',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => RefreshIndicator(
          onRefresh: () async {
            await s.refreshStatus();
            await s.refreshDetails();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              if (s.configError != null) _Notice(s.configError!),
              _StatusCard(service: s),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: _CountTile('Pendientes', s.counts.pending, AppColors.amber)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _CountTile('Sincronizadas', s.counts.synced, AppColors.green)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _CountTile('Rechazadas', s.counts.rejected, AppColors.red)),
                ],
              ),
              const SizedBox(height: 14),
              if (s.message != null || s.lastRunAt != null) _ResultCard(service: s),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: (s.running || !s.loggedIn) ? null : s.syncNow,
                icon: s.running
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.cloud_upload_outlined),
                label: Text(s.running
                    ? 'Enviando… (${s.sentThisRun})'
                    : 'Sincronizar ahora'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (s.rejected.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('Mediciones rechazadas',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const SizedBox(height: 8),
                for (final r in s.rejected)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${fmtDate(r.dateTime)} ${fmtTimeSeconds(r.dateTime)}',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink)),
                        const SizedBox(height: 2),
                        Text(r.reason ?? 'Sin motivo',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.service});

  final SyncService service;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _StatusRow(
            icon: service.hasInternet ? Icons.wifi : Icons.wifi_off,
            label: 'Internet',
            value: service.hasInternet ? 'Disponible' : 'Sin conexión',
            color: service.hasInternet ? AppColors.green : AppColors.grey,
          ),
          const Divider(height: 22, color: AppColors.track),
          _StatusRow(
            icon: service.loggedIn ? Icons.verified_user_outlined : Icons.lock_outline,
            label: 'Sesión',
            value: service.loggedIn ? 'Iniciada' : 'No iniciada',
            color: service.loggedIn ? AppColors.green : AppColors.amber,
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
        ),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text('$value',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.service});

  final SyncService service;

  @override
  Widget build(BuildContext context) {
    final ok = service.lastOk;
    final color = ok ? AppColors.green : AppColors.red;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
              size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (service.lastRunAt != null)
                  Text('Última sincronización: ${timeAgo(service.lastRunAt!)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted)),
                if (service.message != null) ...[
                  const SizedBox(height: 2),
                  Text(service.message!,
                      style: const TextStyle(fontSize: 13, color: AppColors.ink)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
        ],
      ),
    );
  }
}
