// Validación de las direcciones del servidor.
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/core/api_config.dart';

void main() {
  tearDown(() => ApiConfig.setOverride());

  test('la dirección fijada en el código es válida y apunta a los dos servidores',
      () {
    ApiConfig.setOverride(); // sin cambios: se usa lo escrito en api_config.dart
    expect(ApiConfig.validate(), isNull);
    expect(ApiConfig.authUrl, endsWith(':3001')); // inicio de sesión
    expect(ApiConfig.apiUrl, endsWith(':3002')); // monitoreo y sincronización
  });

  test('sin cambios, las dos direcciones apuntan al mismo servidor', () {
    ApiConfig.setOverride();
    expect(Uri.parse(ApiConfig.authUrl).host, Uri.parse(ApiConfig.apiUrl).host);
  });

  test('acepta direcciones http(s) con servidor y puerto', () {
    ApiConfig.setOverride(api: 'http://192.168.10.5:3002', auth: 'https://acceso.ejemplo.com');
    expect(ApiConfig.validate(), isNull);
  });

  test('rechaza otros protocolos', () {
    ApiConfig.setOverride(api: 'ftp://192.168.10.5:3002', auth: 'http://192.168.10.5:3001');
    expect(ApiConfig.validate(), contains('no es válida'));
  });

  test('rechaza direcciones sin servidor', () {
    ApiConfig.setOverride(api: 'http://', auth: 'http://192.168.10.5:3001');
    expect(ApiConfig.validate(), isNotNull);
    ApiConfig.setOverride(api: 'texto cualquiera', auth: 'http://192.168.10.5:3001');
    expect(ApiConfig.validate(), isNotNull);
  });

  test('rechaza credenciales escritas dentro de la URL', () {
    ApiConfig.setOverride(api: 'http://usuario:clave@192.168.10.5:3002', auth: 'http://192.168.10.5:3001');
    expect(ApiConfig.validate(), contains('usuario ni contraseña'));
  });
}
