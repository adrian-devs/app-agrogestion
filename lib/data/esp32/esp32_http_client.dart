import '../remote/http_gateway.dart';
import 'esp32_client.dart';
import 'local_http.dart';

/// Cliente HTTP hacia el SoftAP del ESP32.
class Esp32HttpClient implements Esp32Client {
  Esp32HttpClient({
    this.baseUrl = 'http://192.168.4.1',
    this.timeout = const Duration(seconds: 3),
  });

  final String baseUrl;
  final Duration timeout;

  @override
  Future<String> getStatus() => _get('/estado');

  @override
  Future<String> getMeasurement() => _get('/medicion');

  Future<String> _get(String path) async {
    try {
      final response = await LocalHttp.get('$baseUrl$path', timeout: timeout);

      if (response.status == 503) {
        throw const Esp32Exception(
            Esp32ErrorKind.notReady, 'El ESP32 aún no tiene una lectura.');
      }
      if (response.status != 200) {
        throw Esp32Exception(Esp32ErrorKind.invalidData,
            'Respuesta inesperada del ESP32 (${response.status}).');
      }
      return response.body;
    } on Esp32Exception {
      rethrow;
    } on NetworkUnavailable {
      throw const Esp32Exception(
          Esp32ErrorKind.unreachable, 'No se pudo comunicar con el ESP32.');
    }
  }

  @override
  void close() {}
}
