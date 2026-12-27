// Inicio de sesión contra el contrato real del backend de login.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/data/remote/auth_service.dart';
import 'package:agrogestion/data/remote/http_gateway.dart';
import 'package:agrogestion/data/remote/token_store.dart';

class Req {
  Req(this.method, this.url, this.headers, this.body);
  final String method;
  final String url;
  final Map<String, String> headers;
  final String? body;
}

class FakeGateway implements HttpGateway {
  final List<Req> requests = [];
  final List<Object> queue = []; // HttpResult o una excepción a lanzar
  bool internet = true;

  @override
  Future<bool> hasInternet() async => internet;

  @override
  Future<HttpResult> send(String method, String url,
      {Map<String, String> headers = const {}, String? body}) async {
    requests.add(Req(method, url, headers, body));
    final next = queue.removeAt(0);
    if (next is HttpResult) return next;
    throw next;
  }
}

class MemoryStore implements TokenStore {
  String? access;
  String? refresh;
  String? profile;
  @override
  Future<String?> readAccess() async => access;
  @override
  Future<String?> readRefresh() async => refresh;
  @override
  Future<String?> readProfile() async => profile;
  @override
  Future<void> save({required String access, String? refresh}) async {
    this.access = access;
    if (refresh != null) this.refresh = refresh;
  }
  @override
  Future<void> saveProfile(String json) async => profile = json;
  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
    profile = null;
  }
}

String jwtWithExp(DateTime exp) {
  String enc(String s) => base64Url.encode(utf8.encode(s)).replaceAll('=', '');
  return '${enc('{"alg":"HS256"}')}.${enc('{"exp":${exp.millisecondsSinceEpoch ~/ 1000}}')}.firma';
}

String loginBody({
  String access = 'aaa.bbb.ccc',
  String refresh = 'r-1',
  bool mustChange = false,
  bool verified = true,
  String rol = 'ESTUDIANTE',
  List<String> permisos = const ['MONITOREO_CONSULTAR'],
}) =>
    jsonEncode({
      'access_token': access,
      'refresh_token': refresh,
      'debe_cambiar_clave': mustChange,
      'usuario': {
        'id': 7,
        'cedula': '1316000000',
        'nombres': 'Ana',
        'apellidos': 'Pérez',
        'correo': 'ana@live.uleam.edu.ec',
        'rol': rol,
        'permisos': permisos,
        'carrera': {'id': 1, 'nombre': 'Agropecuaria'},
        'debe_cambiar_clave': mustChange,
        'correo_verificado': verified,
      },
    });

void main() {
  late FakeGateway http;
  late MemoryStore store;
  late AuthService auth;

  setUp(() {
    http = FakeGateway();
    store = MemoryStore();
    auth = AuthService(http: http, store: store, configCheck: () => null);
  });

  group('POST /auth/login', () {
    test('envía correo, password y cliente "movil", y guarda sesión y perfil',
        () async {
      http.queue.add(HttpResult(201, loginBody(permisos: ['MONITOREO_CONSULTAR', 'MONITOREO_CONFIGURAR'])));
      final p = await auth.login('  ANA@live.uleam.edu.ec ', 'Clave*123');

      final r = http.requests.single;
      expect(r.method, 'POST');
      expect(r.url, endsWith('/auth/login'));
      expect(r.headers['Content-Type'], 'application/json');
      final body = jsonDecode(r.body!) as Map<String, dynamic>;
      expect(body['correo'], 'ana@live.uleam.edu.ec');
      expect(body['password'], 'Clave*123');
      expect(body['cliente'], 'movil');
      expect(body.keys.toSet(), {'correo', 'password', 'cliente', 'dispositivo'});

      expect(store.access, 'aaa.bbb.ccc');
      expect(store.refresh, 'r-1');
      expect(p.displayName, 'Ana Pérez');
      expect(p.rol, 'ESTUDIANTE');
      expect(p.has('MONITOREO_CONFIGURAR'), isTrue);
      expect(p.carrera, 'Agropecuaria');
      expect(await auth.storedProfile(), isNotNull);
      expect(await auth.hasSession(), isTrue);
    });

    test('detecta que debe cambiar la contraseña (primer ingreso)', () async {
      http.queue.add(HttpResult(200, loginBody(mustChange: true, verified: false)));
      final p = await auth.login('ana@live.uleam.edu.ec', 'temporal');
      expect(p.debeCambiarClave, isTrue);
      expect(p.correoVerificado, isFalse);
    });

    test('credenciales inválidas: muestra el mensaje del servidor y no guarda nada',
        () async {
      http.queue.add(const HttpResult(
          401, '{"success":false,"statusCode":401,"message":"Credenciales inválidas"}'));
      expect(
        () => auth.login('ana@live.uleam.edu.ec', 'mala'),
        throwsA(isA<AuthException>()
            .having((e) => e.message, 'message', 'Credenciales inválidas')),
      );
      await Future<void>.delayed(Duration.zero);
      expect(await auth.hasSession(), isFalse);
    });

    test('un error de validación (lista) muestra el primer mensaje', () async {
      http.queue.add(const HttpResult(
          400, '{"statusCode":400,"message":["correo inválido","otro"]}'));
      expect(() => auth.login('a@b.co', 'x'),
          throwsA(isA<AuthException>().having((e) => e.message, 'm', 'correo inválido')));
    });

    test('demasiados intentos (429) da un mensaje claro', () async {
      http.queue.add(const HttpResult(429, '{}'));
      expect(() => auth.login('a@b.co', 'x'),
          throwsA(isA<AuthException>().having((e) => e.message, 'm', contains('Espera un minuto'))));
    });

    test('sin correo o contraseña no llama al servidor', () async {
      expect(() => auth.login('', 'x'), throwsA(isA<AuthException>()));
      expect(() => auth.login('a@b.co', ''), throwsA(isA<AuthException>()));
      expect(http.requests, isEmpty);
    });

    test('una respuesta sin refresh token se considera inválida', () async {
      http.queue.add(HttpResult(
          200, jsonEncode({'access_token': 'aaa.bbb.ccc', 'usuario': {'id': 1}})));
      expect(() => auth.login('a@b.co', 'x'), throwsA(isA<AuthException>()));
    });
  });

  group('Renovación del token', () {
    test('un token vigente se usa sin llamar al servidor', () async {
      final t = jwtWithExp(DateTime.now().toUtc().add(const Duration(hours: 1)));
      store.access = t;
      expect(await auth.validAccessToken(), t);
      expect(http.requests, isEmpty);
    });

    test('un token por vencer se renueva y se guardan AMBOS tokens nuevos',
        () async {
      store.access = jwtWithExp(DateTime.now().toUtc().add(const Duration(seconds: 30)));
      store.refresh = 'r-1';
      http.queue.add(const HttpResult(
          200, '{"access_token":"nuevo.tok.en","refresh_token":"r-2"}'));

      expect(await auth.validAccessToken(), 'nuevo.tok.en');
      final r = http.requests.single;
      expect(r.url, endsWith('/auth/refresh'));
      expect(jsonDecode(r.body!), {'refresh_token': 'r-1'});
      expect(store.refresh, 'r-2'); // el anterior deja de servir
    });

    test('si el servidor da la sesión por terminada, se borra y devuelve null',
        () async {
      store.access = jwtWithExp(DateTime.now().toUtc().subtract(const Duration(hours: 1)));
      store.refresh = 'r-1';
      http.queue.add(const HttpResult(401, '{}'));
      expect(await auth.validAccessToken(), isNull);
      expect(await auth.hasSession(), isFalse);
    });

    test('dos renovaciones a la vez hacen UNA sola llamada (el token rota)',
        () async {
      store.access = jwtWithExp(DateTime.now().toUtc().add(const Duration(seconds: 10)));
      store.refresh = 'r-1';
      http.queue.add(const HttpResult(
          200, '{"access_token":"nuevo.tok.en","refresh_token":"r-2"}'));

      final results = await Future.wait([
        auth.validAccessToken(forceRefresh: true),
        auth.validAccessToken(forceRefresh: true),
      ]);
      expect(results, ['nuevo.tok.en', 'nuevo.tok.en']);
      expect(http.requests, hasLength(1));
    });

    test('sin conexión y con el token aún válido se sigue usando', () async {
      final t = jwtWithExp(DateTime.now().toUtc().add(const Duration(seconds: 30)));
      store.access = t;
      store.refresh = 'r-1';
      http.queue.add(const NetworkUnavailable());
      expect(await auth.validAccessToken(), t);
    });

    test('sin conexión y con el token vencido, el error se propaga', () async {
      store.access = jwtWithExp(DateTime.now().toUtc().subtract(const Duration(minutes: 5)));
      store.refresh = 'r-1';
      http.queue.add(const NetworkUnavailable());
      expect(() => auth.validAccessToken(), throwsA(isA<NetworkUnavailable>()));
    });
  });

  group('Primer ingreso y cambio de contraseña', () {
    Future<void> logged({bool mustChange = true, bool verified = false}) async {
      store.access = jwtWithExp(DateTime.now().toUtc().add(const Duration(hours: 1)));
      store.refresh = 'r-1';
      http.queue.add(HttpResult(200, loginBody(mustChange: mustChange, verified: verified)));
      await auth.login('ana@live.uleam.edu.ec', 'x');
      http.requests.clear();
    }

    test('cambiar-clave envía claveActual, nuevaClave y codigo con el token',
        () async {
      await logged();
      http.queue.add(const HttpResult(200, '{"message":"ok"}'));
      final updated = await auth.changePassword(
          currentPassword: '1316000000', newPassword: 'Nueva*123', code: '123456');

      final r = http.requests.single;
      expect(r.url, endsWith('/auth/cambiar-clave'));
      expect(r.headers['Authorization'], startsWith('Bearer '));
      expect(r.headers['Content-Type'], 'application/json');
      expect(jsonDecode(r.body!), {
        'claveActual': '1316000000',
        'nuevaClave': 'Nueva*123',
        'codigo': '123456',
      });
      expect(updated!.debeCambiarClave, isFalse);
      expect(updated.correoVerificado, isTrue);
    });

    test('sin código no se envía el campo "codigo"', () async {
      await logged(mustChange: false, verified: true);
      http.queue.add(const HttpResult(200, '{}'));
      await auth.changePassword(currentPassword: 'Vieja*123', newPassword: 'Nueva*123');
      expect((jsonDecode(http.requests.single.body!) as Map).containsKey('codigo'), isFalse);
    });

    test('enviar código de verificación', () async {
      await logged();
      http.queue.add(const HttpResult(
          200, '{"verificado":false,"correo":"ana@live.uleam.edu.ec","expira_en":"10 minutos"}'));
      final info = await auth.sendVerificationCode();
      expect(http.requests.single.url, endsWith('/auth/verificacion/enviar'));
      expect(info.alreadyVerified, isFalse);
      expect(info.email, 'ana@live.uleam.edu.ec');
    });

    test('un 401 renueva y reintenta una vez', () async {
      await logged();
      http.queue
        ..add(const HttpResult(401, '{}'))
        ..add(const HttpResult(
            200, '{"access_token":"nuevo.tok.en","refresh_token":"r-2"}'))
        ..add(const HttpResult(200, '{"id":7}'));
      await auth.fetchProfile();
      expect(http.requests, hasLength(3));
      expect(http.requests[2].headers['Authorization'], 'Bearer nuevo.tok.en');
    });

    test('si sigue el 401 la sesión terminó y se borra', () async {
      await logged();
      http.queue
        ..add(const HttpResult(401, '{}'))
        ..add(const HttpResult(401, '{}')); // la renovación también falla
      expect(() => auth.fetchProfile(), throwsA(isA<SessionEndedException>()));
      await Future<void>.delayed(Duration.zero);
    });
  });

  group('Recuperar contraseña y cerrar sesión', () {
    test('recuperar envía solo el correo', () async {
      http.queue.add(const HttpResult(200, '{"message":"Si el correo está registrado..."}'));
      final msg = await auth.requestRecovery(' Ana@Live.uleam.edu.ec ');
      expect(http.requests.single.url, endsWith('/auth/recuperar'));
      expect(jsonDecode(http.requests.single.body!), {'correo': 'ana@live.uleam.edu.ec'});
      expect(msg, startsWith('Si el correo'));
    });

    test('reset-password envía token y newPassword', () async {
      http.queue.add(const HttpResult(200, '{}'));
      await auth.resetPassword(token: 'a' * 64, newPassword: 'Nueva*123');
      expect(http.requests.single.url, endsWith('/auth/reset-password'));
      expect(jsonDecode(http.requests.single.body!),
          {'token': 'a' * 64, 'newPassword': 'Nueva*123'});
    });

    test('cerrar sesión avisa al servidor y borra lo local', () async {
      store.access = 'aaa.bbb.ccc';
      store.refresh = 'r-1';
      http.queue.add(const HttpResult(200, '{}'));
      await auth.logout();
      expect(http.requests.single.url, endsWith('/auth/logout'));
      expect(store.access, isNull);
      expect(store.refresh, isNull);
    });

    test('cerrar sesión sin internet igual borra lo local', () async {
      store.access = 'aaa.bbb.ccc';
      store.refresh = 'r-1';
      http.internet = false;
      await auth.logout();
      expect(http.requests, isEmpty);
      expect(await auth.hasSession(), isFalse);
    });

    test('cerrar sesión con el servidor caído igual borra lo local', () async {
      store.access = 'aaa.bbb.ccc';
      http.queue.add(const NetworkUnavailable());
      await auth.logout();
      expect(await auth.hasSession(), isFalse);
    });
  });
}
