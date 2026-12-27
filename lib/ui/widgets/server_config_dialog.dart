import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../data/remote/server_settings.dart';

/// Cambia la IP del servidor sin volver a compilar (solo en desarrollo).
/// Devuelve true si se cambió la dirección.
Future<bool> showServerConfigDialog(BuildContext context) async {
  final changed = await showDialog<bool>(
    context: context,
    builder: (_) => const _ServerConfigDialog(),
  );
  return changed ?? false;
}

class _ServerConfigDialog extends StatefulWidget {
  const _ServerConfigDialog();

  @override
  State<_ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<_ServerConfigDialog> {
  // El controlador vive y muere con el diálogo (no se libera antes de tiempo).
  late final TextEditingController _controller =
      TextEditingController(text: ServerSettings.currentHost());
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (!ServerSettings.isValidHost(value)) {
      setState(() => _error = 'Escribe una IP o nombre válido');
      return;
    }
    setState(() => _busy = true);
    await ServerSettings.saveHost(value);
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _reset() async {
    setState(() => _busy = true);
    await ServerSettings.reset();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final host = _controller.text.trim();
    final valid = ServerSettings.isValidHost(host);
    return AlertDialog(
      title: const Text('Servidor'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
              'Escribe la IP de la computadora donde corren los servidores. '
              'El celular debe estar en la misma red Wi-Fi.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: 'IP o dirección',
              hintText: '192.168.10.5',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
          if (valid) ...[
            const SizedBox(height: 10),
            Text(
                'Login: ${ServerSettings.loginUrl(host)}\n'
                'Monitoreo: ${ServerSettings.monitoringUrl(host)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ],
      ),
      actions: [
        TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: const Text('Cancelar')),
        TextButton(onPressed: _busy ? null : _reset, child: const Text('Restablecer')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Guardar')),
      ],
    );
  }
}
