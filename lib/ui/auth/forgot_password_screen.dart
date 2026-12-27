import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../logic/password_rules.dart';
import '../../logic/session_controller.dart';
import '../widgets/app_logo.dart';
import '../widgets/password_checklist.dart';
import 'auth_widgets.dart';

/// Recuperar la contraseña: 1) pedir el correo, 2) escribir la nueva con el
/// enlace que llega al correo.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _link = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  int _step = 0;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _link.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _sendEmail() async {
    FocusScope.of(context).unfocus();
    if (!isValidEmail(_email.text)) {
      setState(() => _error = 'Ingrese un correo electrónico válido');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await widget.session.requestRecovery(_email.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = r.error;
      if (r.error == null) {
        _info = r.message;
        _step = 1;
      }
    });
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    final token = extractRecoveryToken(_link.text);
    if (token == null) {
      setState(() => _error = 'Pega el enlace completo del correo o el código que va después de «token=».');
      return;
    }
    final invalid = PasswordRules.validate(_password.text);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'Las contraseñas no coinciden');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.session
        .resetPassword(token: token, newPassword: _password.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop('reset');
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: const Text('Recuperar contraseña',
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
                      const SizedBox(height: 16),
                      if (_step == 0) ..._stepEmail() else ..._stepReset(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _stepEmail() => [
        const Text('Escribe tu correo y te enviaremos un enlace para crear una nueva contraseña.',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
        const SizedBox(height: 18),
        LabeledField(
          label: 'Correo',
          controller: _email,
          hint: 'Ingrese su correo',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          enabled: !_busy,
          onSubmitted: (_) => _sendEmail(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          FormMessage(_error!, isError: true),
        ],
        const SizedBox(height: 18),
        PrimaryButton(label: 'Enviar enlace', busy: _busy, onPressed: _sendEmail),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => setState(() {
            _step = 1;
            _error = null;
          }),
          child: const Text('Ya tengo el enlace del correo'),
        ),
      ];

  List<Widget> _stepReset() => [
        if (_info != null) ...[
          FormMessage(_info!),
          const SizedBox(height: 14),
        ],
        const Text(
            'Abre el correo, copia el enlace (vale 15 minutos) y pégalo aquí. '
            'Después escribe tu nueva contraseña.',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Enlace o código del correo',
          controller: _link,
          hint: 'Pega aquí el enlace',
          icon: Icons.link,
          enabled: !_busy,
        ),
        const SizedBox(height: 14),
        LabeledField(
          label: 'Nueva contraseña',
          controller: _password,
          hint: '••••••••',
          icon: Icons.lock_outline,
          obscure: true,
          enabled: !_busy,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        PasswordChecklist(password: _password.text),
        const SizedBox(height: 14),
        LabeledField(
          label: 'Confirmar contraseña',
          controller: _confirm,
          hint: '••••••••',
          icon: Icons.lock_outline,
          obscure: true,
          enabled: !_busy,
          onSubmitted: (_) => _reset(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          FormMessage(_error!, isError: true),
        ],
        const SizedBox(height: 18),
        PrimaryButton(label: 'Cambiar contraseña', busy: _busy, onPressed: _reset),
        TextButton(
          onPressed: _busy ? null : () => setState(() {
            _step = 0;
            _error = null;
          }),
          child: const Text('Pedir un enlace nuevo'),
        ),
      ];
}
