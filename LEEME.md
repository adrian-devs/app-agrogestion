# agrogestion (proyecto `agrogestion`) - Sprint 1 al 5 + inicio de sesión

Este zip contiene TODO el código escrito hasta ahora:
  lib/      código completo de la app
  test/     pruebas
  android/  MainActivity.kt y AndroidManifest.xml (listos)

NO incluye los archivos que genera Flutter (pubspec.yaml, build.gradle.kts, etc.).
Esos ya los tienes de `flutter create`.

## IMPORTANTE al copiar
Esta versión reorganiza la pantalla principal. ANTES de copiar, borra de tu proyecto
las carpetas `lib/` y `test/` (y haz copia si quieres conservarlas), y luego copia las
de este zip. Si solo copias encima, quedaría el archivo viejo lib/ui/monitoring_screen.dart
y la app no compila. Copia también `android/` (cambió MainActivity.kt).

## Comandos (en este orden)
  flutter pub add drift drift_flutter path_provider flutter_local_notifications:^20.1.0 flutter_secure_storage
  flutter pub add flutter_localizations --sdk=flutter
  flutter pub add dev:drift_dev dev:build_runner
  flutter pub get
  dart run build_runner build

(Si ya los tenías instalados, no pasa nada por repetirlos.)

## android/app/build.gradle.kts (si no lo tienes ya)
  compileOptions { isCoreLibraryDesugaringEnabled = true ... Java 17 }
  dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }

## Dirección del servidor (se configura en el CÓDIGO, no en la app)
La app NO muestra ni permite cambiar la dirección del servidor: así los estudiantes no
tienen que tocar nada. La dirección está fijada en un solo lugar:

  lib/core/api_config.dart   ->  _defaultAuthUrl  (inicio de sesión, puerto 3001)
                                 _defaultApiUrl   (monitoreo y sincronización, puerto 3002)

Si la computadora/servidor cambia de IP, se edita ahí y se genera la app de nuevo.
Recomendado: darle una IP fija a la computadora del servidor (reserva en el router) o
usar un dominio, para que la dirección no cambie.

La versión final (release) solo se conecta por https://. Con http:// solo funcionan las
versiones de depuración (flutter run).

## Ejecutar en el celular Android
  flutter run

## Primer ingreso
  - Se inicia sesión con el CORREO y la contraseña de la cuenta (la crea el administrador o el docente).
  - Si es la primera vez, la app pide cambiar la contraseña temporal y el código de 6 dígitos que llega al correo.
  - Después la app abre sin internet mientras la sesión siga guardada en el teléfono.

Si tu proyecto NO se llama `agrogestion`, cambia `package:agrogestion/` en test/
y el `package` de MainActivity.kt.

## Seguridad (ver SEGURIDAD.md)
  flutter analyze
  flutter test
- En depuración (flutter run) se permite http hacia la IP de tu computadora.
- En la versión final (release/profile) solo se permite https, salvo el ESP32 (192.168.4.1).
- Versión final ofuscada:
  flutter build apk --release --obfuscate --split-debug-info=build/symbols --dart-define=API_URL=https://... --dart-define=AUTH_URL=https://...
