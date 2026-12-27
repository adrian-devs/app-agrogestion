import 'package:flutter/foundation.dart';
import '../core/app_log.dart';

/// Registro de errores. En desarrollo muestra el detalle; en la versión final
/// solo el contexto y el tipo de error, para no dejar en el registro del
/// sistema consultas SQL, rutas, direcciones ni datos de sesión.
void appLog(String context, [Object? error]) {
  if (error == null) {
    debugPrint(context);
  } else if (kReleaseMode) {
    debugPrint('$context (${error.runtimeType})');
  } else {
    debugPrint('$context: $error');
  }
}

/// Texto de un fallo de red para el usuario: con detalle técnico solo en
/// desarrollo; en la versión final, un mensaje general.
String networkErrorText(String detail) =>
    kReleaseMode ? 'No se pudo comunicar con el servidor.' : detail;
