import 'package:flutter/material.dart';

import '../../core/api_config.dart';
import '../../core/app_colors.dart';
import '../../core/brand.dart';
import '../../logic/password_rules.dart';
import '../../logic/session_controller.dart';
import '../widgets/app_logo.dart';
import 'auth_widgets.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  String? _error;
  int _failures = 0;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return; // evita doble toque: el servidor lo contaría dos veces
    FocusScope.of(context).unfocus();

    if (!isValidEmail(_email.text)) {
      setState(() => _error = 'Ingrese un correo electrónico válido');
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _error = 'La contraseña es requerida');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.session.login(_email.text, _password.text);
    if (!mounted) return; // si entró, la pantalla ya fue reemplazada
    setState(() {
      _busy = false;
      _error = error;
      if (error != null && error.toLowerCase().contains('credenciales')) _failures++;
    });
  }

  Future<void> _forgot() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ForgotPasswordScreen(session: widget.session)),
    );
    if (result == 'reset' && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contraseña actualizada. Ya puedes iniciar sesión.')),
      );
    }
  }

  void _createAccount() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear cuenta'),
        content: const Text(
            'Las cuentas las crea el administrador o tu docente. Pídele que te '
            'registre; en tu primer ingreso la app te pedirá cambiar la '
            'contraseña temporal.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(), child: const Text('Entendido')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ApiConfig.validate();
    final notice = widget.session.notice;

    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8)),
                    ],
                  ),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: AppLogo(size: 104)),
                        const SizedBox(height: 14),
                        const Text(kAppName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink)),
                        const SizedBox(height: 4),
                        const Text(kAppTagline,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        const SizedBox(height: 24),
                        if (notice != null) ...[
                          FormMessage(notice),
                          const SizedBox(height: 14),
                        ],
                        if (config != null) ...[
                          FormMessage(config),
                          const SizedBox(height: 14),
                        ],
                        LabeledField(
                          label: 'Correo',
                          controller: _email,
                          hint: 'Ingrese su correo',
                          icon: Icons.person_outline,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !_busy,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 16),
                        LabeledField(
                          label: 'Contraseña',
                          controller: _password,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscure: _hidden,
                          enabled: !_busy,
                          autofillHints: const [AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          suffix: IconButton(
                            icon: Icon(
                                _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                size: 20,
                                color: AppColors.textLight),
                            onPressed: () => setState(() => _hidden = !_hidden),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          FormMessage(_error!, isError: true),
                        ],
                        if (_failures >= 3) ...[
                          const SizedBox(height: 10),
                          const FormMessage(
                              'Tras 5 intentos fallidos la cuenta se bloquea. Si no '
                              'recuerdas tu contraseña, usa «¿Olvidé mi contraseña?».'),
                        ],
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Iniciar Sesión',
                          trailing: Icons.arrow_forward,
                          busy: _busy,
                          onPressed: config == null ? _submit : null,
                        ),
                        const SizedBox(height: 18),
                        const Divider(height: 1, color: AppColors.track),
                        const SizedBox(height: 14),
                        Center(
                          child: TextButton(
                            onPressed: _busy ? null : _forgot,
                            child: const Text('¿Olvidé mi contraseña?',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink)),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('¿No tienes cuenta?',
                                style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                            TextButton(
                              onPressed: _busy ? null : _createAccount,
                              child: const Text('Crear cuenta',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.green)),
                            ),
                          ],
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
