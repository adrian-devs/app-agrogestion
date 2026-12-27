// Estado de la sesión: arranque sin internet, roles y cierre de sesión.
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/remote/auth_service.dart';
import 'package:agrogestion/data/remote/http_gateway.dart';
import 'package:agrogestion/logic/session_controller.dart';

import 'auth_service_test.dart' show FakeGateway, MemoryStore, loginBody, jwtWithExp;

void main() {
  late FakeGateway http;
  late MemoryStore store;
  late AuthService auth;
  late SessionController session;

  setUp(() {
    http = FakeGateway();
    store = MemoryStore();
    auth = AuthService(http: http, store: store, configCheck: () => null);
    session = SessionController(auth: auth, probe: http);
  });

  tearDown(() => session.dispose());

  Future<void> seedSession({
    bool mustChange = false,
    String rol = 'ESTUDIANTE',
    List<String> permisos = const ['MONITOREO_CONSULTAR'],
  }) async {
    http.queue.add(HttpResult(
        200, loginBody(mustChange: mustChange, rol: rol, permisos: permisos)));
    await auth.login('ana@live.uleam.edu.ec', 'x');
    http.requests.clear();
    // Sin internet por defecto: la actualización de permisos en segundo plano
    // no interfiere con lo que cada prueba prepara.
    http.internet = false;
  }

  test('sin sesión guardada se muestra el login', () async {
    await session.init();
    expect(session.status, SessionStatus.signedOut);
  });

  test('con sesión guardada la app abre SIN internet y sin llamar al servidor',
      () async {
    await seedSession();
    http.internet = false;
    await session.init();
    expect(session.status, SessionStatus.active);
    expect(session.profile!.displayName, 'Ana Pérez');
    expect(http.requests, isEmpty);
  });

  test('con la contraseña temporal pendiente exige cambiarla', () async {
    await seedSession(mustChange: true);
    http.internet = false;
    await session.init();
    expect(session.status, SessionStatus.mustChangePassword);
  });

  test('iniciar sesión correctamente entra a la app', () async {
    await session.init();
    http.queue.add(HttpResult(200, loginBody()));
    final error = await session.login('ana@live.uleam.edu.ec', 'Clave*123');
    expect(error, isNull);
    expect(session.status, SessionStatus.active);
  });

  test('primer ingreso: tras iniciar sesión pide cambiar la contraseña', () async {
    await session.init();
    http.queue.add(HttpResult(200, loginBody(mustChange: true)));
    await session.login('ana@live.uleam.edu.ec', 'temporal');
    expect(session.status, SessionStatus.mustChangePassword);
  });

  test('credenciales incorrectas devuelven el mensaje y no entran', () async {
    await session.init();
    http.queue.add(const HttpResult(401, '{"message":"Credenciales inválidas"}'));
    final error = await session.login('ana@live.uleam.edu.ec', 'mala');
    expect(error, 'Credenciales inválidas');
    expect(session.status, SessionStatus.signedOut);
  });

  test('sin internet el login explica que necesita conexión', () async {
    await session.init();
    http.queue.add(const NetworkUnavailable());
    final error = await session.login('ana@live.uleam.edu.ec', 'x');
    expect(error, contains('conexión'));
    expect(session.status, SessionStatus.signedOut);
  });

  test('cambiar la contraseña en el primer ingreso deja entrar a la app', () async {
    await session.init();
    http.queue.add(HttpResult(200, loginBody(mustChange: true, verified: false)));
    await session.login('ana@live.uleam.edu.ec', 'temporal');
    http.queue.add(const HttpResult(200, '{}'));
    final error = await session.changePassword(
        currentPassword: 'temporal', newPassword: 'Nueva*123', code: '123456');
    expect(error, isNull);
    expect(session.status, SessionStatus.active);
    expect(session.profile!.debeCambiarClave, isFalse);
  });

  test('cerrar sesión vuelve al login y borra la sesión del teléfono', () async {
    await seedSession();
    await session.init();
    http.queue.add(const HttpResult(200, '{}'));
    await session.logout();
    expect(session.status, SessionStatus.signedOut);
    expect(await auth.hasSession(), isFalse);
  });

  test('si la sesión terminó, vuelve al login con un aviso', () async {
    await seedSession();
    await session.init();
    await session.expire('Tu sesión terminó.');
    expect(session.status, SessionStatus.signedOut);
    expect(session.notice, 'Tu sesión terminó.');
    expect(await auth.hasSession(), isFalse);
  });

  test('si el servidor da la sesión por terminada al actualizar permisos, sale',
      () async {
    await seedSession();
    http.internet = true;
    store.access = jwtWithExp(DateTime.now().toUtc().add(const Duration(hours: 1)));
    http.queue
      ..add(const HttpResult(401, '{}'))
      ..add(const HttpResult(401, '{}')); // /auth/me y la renovación
    await session.init(); // inicia la actualización en segundo plano
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(session.status, SessionStatus.signedOut);
  });

  group('Roles', () {
    test('un estudiante solo consulta los rangos', () async {
      await seedSession();
      await session.init();
      expect(session.canEditThresholds, isFalse);
    });

    test('un docente puede modificarlos', () async {
      await seedSession(rol: 'DOCENTE', permisos: ['MONITOREO_CONSULTAR']);
      await session.init();
      expect(session.canEditThresholds, isTrue);
    });

    test('el permiso MONITOREO_CONFIGURAR también habilita la edición', () async {
      await seedSession(permisos: ['MONITOREO_CONSULTAR', 'MONITOREO_CONFIGURAR']);
      await session.init();
      expect(session.canEditThresholds, isTrue);
    });
  });

  group('Inicio de sesión: protecciones', () {
    test('un correo con formato inválido no llama al servidor', () async {
      await session.init();
      for (final mail in ['', 'ana', 'ana@', '@live.com', 'ana live@x.com']) {
        expect(await session.login(mail, 'Clave*123'), isNotNull, reason: mail);
      }
      expect(http.requests, isEmpty);
    });

    test('una contraseña vacía o excesivamente larga no llama al servidor',
        () async {
      await session.init();
      expect(await session.login('ana@live.uleam.edu.ec', ''), isNotNull);
      expect(await session.login('ana@live.uleam.edu.ec', 'a' * 129), isNotNull);
      expect(http.requests, isEmpty);
    });

    test('CP: dos inicios de sesión a la vez hacen UNA sola llamada', () async {
      await session.init();
      http.queue.add(HttpResult(200, loginBody()));
      final first = session.login('ana@live.uleam.edu.ec', 'Clave*123');
      final second = session.login('ana@live.uleam.edu.ec', 'Clave*123');
      final results = await Future.wait([first, second]);
      expect(results.where((e) => e == null), hasLength(1));
      expect(results.whereType<String>().single, contains('en curso'));
      expect(http.requests, hasLength(1));
    });

    test('CP20: al cerrar sesión no queda ninguna credencial guardada', () async {
      await seedSession();
      await session.init();
      await session.logout();
      expect(store.access, isNull);
      expect(store.refresh, isNull);
      expect(store.profile, isNull);
      expect(session.profile, isNull);
      expect(session.canEditThresholds, isFalse);
    });

    test('con un rol desconocido no se puede modificar nada', () async {
      await seedSession(rol: 'INVITADO', permisos: const []);
      await session.init();
      expect(session.canEditThresholds, isFalse);
    });
  });
}
