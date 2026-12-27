import 'package:flutter/material.dart';

import '../data/remote/auth_service.dart';
import '../data/remote/http_gateway.dart';
import '../logic/session_controller.dart';
import 'auth/change_password_screen.dart';
import 'auth/login_screen.dart';
import 'home_shell.dart';
import 'widgets/app_logo.dart';

/// Decide qué pantalla mostrar según la sesión.
class AppGate extends StatelessWidget {
  const AppGate({
    super.key,
    required this.session,
    required this.auth,
    required this.gateway,
  });

  final SessionController session;
  final AuthService auth;
  final HttpGateway gateway;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => switch (session.status) {
        SessionStatus.loading => const _Splash(),
        SessionStatus.signedOut => LoginScreen(session: session),
        SessionStatus.mustChangePassword =>
          ChangePasswordScreen(session: session, forced: true),
        SessionStatus.active =>
          HomeShell(session: session, auth: auth, gateway: gateway),
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: AppLogo(size: 120)),
    );
  }
}
