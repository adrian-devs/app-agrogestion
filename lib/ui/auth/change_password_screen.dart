import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../logic/password_rules.dart';
import '../../logic/session_controller.dart';
import '../widgets/app_logo.dart';
import '../widgets/password_checklist.dart';
import 'auth_widgets.dart';

/// Cambio de contraseña.
///  - [forced]: primer ingreso con la contraseña temporal. No se puede omitir
///    y, si el correo aún no está verificado, pide el código de 6 dígitos que
///    llega al correo.
///  - voluntario: desde el menú de la cuenta.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.session, this.forced = false});

  final SessionController session;
  final bool forced;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _code = TextEditingController();

  bool _busy = false;
  String? _error;
  String? _codeInfo;
  int _cooldown = 0;
  Timer? _timer;

  bool get _needsCode =>
      widget.forced && !(widget.session.profile?.correoVerificado ?? true);

  @override
  void initState() {
    super.initState();
    if (_needsCode) _sendCode(); // el código llega al abrir la pantalla
  }

  @override
  void dispose() {
    _timer?.cancel();
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_cooldown > 0) return;
    setState(() {
      _error = null;
      _codeInfo = null;
    });
    final r = await widget.session.sendVerificationCode();
    if (!mounted) return;
    setState(() {
      if (r.error != null) {
        _error = r.error;
      } else if (r.verified) {
        _codeInfo = 'Tu correo ya está verificado.';
      } else {
        _codeInfo = 'Te enviamos un código de 6 dígitos a ${r.email ?? 'tu correo'}.';
        _startCooldown();
      }
    });
  }

  void _startCooldown() {
    _cooldown = 60; // el servidor permite un código nuevo por minuto
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() {
        _cooldown--;
        if (_cooldown <= 0) t.cancel();
      });
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_current.text.isEmpty) {
      setState(() => _error = 'La contraseña actual es requerida');
      return;
    }
    final invalid = PasswordRules.validate(_new.text);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    if (_new.text != _confirm.text) {
      setState(() => _error = 'Las contraseñas no coinciden');
      return;
    }
    if (_new.text == _current.text) {
      setState(() => _error = 'La nueva contraseña debe ser distinta de la actual');
      return;
    }
    if (_needsCode && !RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
      setState(() => _error = 'El código debe tener 6 dígitos');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.session.changePassword(
      currentPassword: _current.text,
      newPassword: _new.text,
      code: _needsCode ? _code.text.trim() : null,
    );
    if (!mounted) return;
    if (error == null) {
      // En el primer ingreso la app continúa sola; si es voluntario, se cierra.
      if (!widget.forced) navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Contraseña actualizada.')));
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final forced = widget.forced;
    return PopScope(
      canPop: !forced,
      child: Scaffold(
        appBar: forced
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                foregroundColor: AppColors.ink,
                elevation: 0,
                title: const Text('Cambiar contraseña',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
        body: AuthBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: AppLogo(size: 72)),
                        const SizedBox(height: 14),
                        Text(forced ? 'Crea tu contraseña' : 'Cambiar contraseña',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink)),
                        const SizedBox(height: 6),
                        Text(
                            forced
                                ? 'Por seguridad debes cambiar la contraseña temporal antes de continuar.'
                                : 'Escribe tu contraseña actual y la nueva.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        const SizedBox(height: 20),
                        LabeledField(
                          label: forced ? 'Contraseña temporal' : 'Contraseña actual',
                          controller: _current,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscure: true,
                          enabled: !_busy,
                        ),
                        const SizedBox(height: 14),
                        LabeledField(
                          label: 'Nueva contraseña',
                          controller: _new,
                          hint: '••••••••',
                          icon: Icons.lock_reset,
                          obscure: true,
                          enabled: !_busy,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 8),
                        PasswordChecklist(password: _new.text),
                        const SizedBox(height: 14),
                        LabeledField(
                          label: 'Confirmar contraseña',
                          controller: _confirm,
                          hint: '••••••••',
                          icon: Icons.lock_reset,
                          obscure: true,
                          enabled: !_busy,
                        ),
                        if (_needsCode) ...[
                          const SizedBox(height: 14),
                          LabeledField(
                            label: 'Código del correo',
                            controller: _code,
                            hint: '6 dígitos',
                            icon: Icons.pin_outlined,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            enabled: !_busy,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: (_busy || _cooldown > 0) ? null : _sendCode,
                              child: Text(_cooldown > 0
                                  ? 'Reenviar código ($_cooldown s)'
                                  : 'Enviar código'),
                            ),
                          ),
                        ],
                        if (_codeInfo != null) ...[
                          const SizedBox(height: 6),
                          FormMessage(_codeInfo!),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          FormMessage(_error!, isError: true),
                        ],
                        const SizedBox(height: 18),
                        PrimaryButton(
                            label: 'Guardar contraseña', busy: _busy, onPressed: _submit),
                        if (forced)
                          TextButton(
                            onPressed: _busy ? null : widget.session.logout,
                            child: const Text('Cerrar sesión'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
