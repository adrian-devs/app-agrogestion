import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_colors.dart';
import 'core/brand.dart';
import 'data/esp32/network_binder.dart';
import 'data/local/legacy_db_migration.dart';
import 'data/remote/auth_service.dart';
import 'data/remote/http_gateway.dart';
import 'data/remote/legacy_server_cleanup.dart';
import 'data/remote/token_store.dart';
import 'logic/session_controller.dart';
import 'ui/app_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NetworkBinder.unbind();
  await migrateLegacyDatabase();
  await clearOldServerOverride();
  runApp(const AgrogestionApp());
}

class AgrogestionApp extends StatefulWidget {
  const AgrogestionApp({super.key});

  @override
  State<AgrogestionApp> createState() => _AgrogestionAppState();
}

class _AgrogestionAppState extends State<AgrogestionApp> {
  late final NativeHttpGateway _gateway;
  late final AuthService _auth;
  late final SessionController _session;

  @override
  void initState() {
    super.initState();
    _gateway = NativeHttpGateway();
    _auth = AuthService(http: _gateway, store: const SecureTokenStore());
    _session = SessionController(auth: _auth, probe: _gateway)..init();
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      // Español para los selectores de fecha.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorSchemeSeed: AppColors.green,
      ),
      home: AppGate(session: _session, auth: _auth, gateway: _gateway),
    );
  }
}
