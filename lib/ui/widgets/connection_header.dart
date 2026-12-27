import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/brand.dart';
import '../../core/connection_status.dart';
import '../../core/time_ago.dart';
import '../../data/models/user_profile.dart';
import 'app_logo.dart';

enum AccountAction { changePassword, logout }

class ConnectionHeader extends StatefulWidget {
  const ConnectionHeader({
    super.key,
    required this.status,
    required this.lastUpdate,
    required this.profile,
    required this.onAccountAction,
  });

  final ConnectionStatus status;
  final DateTime? lastUpdate;
  final UserProfile? profile;
  final ValueChanged<AccountAction> onAccountAction;

  @override
  State<ConnectionHeader> createState() => _ConnectionHeaderState();
}

class _ConnectionHeaderState extends State<ConnectionHeader> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Refresca el "hace X min" sin depender de que lleguen datos nuevos.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (widget.status) {
      ConnectionStatus.connected => ('Conectado', AppColors.green),
      ConnectionStatus.connecting => ('Conectando', AppColors.amber),
      ConnectionStatus.disconnected => ('Desconectado', AppColors.grey),
      ConnectionStatus.error => ('Error', AppColors.red),
    };

    final last = widget.lastUpdate;
    String detail = '';
    if (widget.status == ConnectionStatus.connected) {
      detail = last == null ? 'esperando datos' : timeAgo(last);
    } else if (last != null && widget.status != ConnectionStatus.connecting) {
      detail = 'último dato ${timeAgo(last)}';
    }

    final p = widget.profile;
    final initial = (p?.displayName.isNotEmpty ?? false)
        ? p!.displayName.characters.first.toUpperCase()
        : '?';

    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
          child: Row(
            children: [
              const AppLogo(size: 34),
              const SizedBox(width: 10),
              const Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    kAppName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: color),
                      const SizedBox(width: 6),
                      Text(label,
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700, color: color)),
                    ],
                  ),
                  if (detail.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(detail,
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ],
              ),
              const SizedBox(width: 6),
              PopupMenuButton<AccountAction>(
                tooltip: 'Cuenta',
                onSelected: widget.onAccountAction,
                offset: const Offset(0, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                itemBuilder: (context) => [
                  if (p != null)
                    PopupMenuItem<AccountAction>(
                      enabled: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.displayName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, color: AppColors.ink)),
                          Text(p.correo,
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          Text(p.rol,
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.green)),
                        ],
                      ),
                    ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: AccountAction.changePassword,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.lock_reset),
                      title: Text('Cambiar contraseña'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: AccountAction.logout,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.logout),
                      title: Text('Cerrar sesión'),
                    ),
                  ),
                ],
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: const Color(0xFFA7F3A8),
                  child: Text(initial,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
