# agrogestion - Revisión y fortalecimiento de seguridad (app móvil)

Alcance: SOLO el código de la app Flutter. No se tocó el backend, la API, PostgreSQL
ni el firmware del ESP32. Todo lo que aquí se afirma como "hecho" está escrito en el
código; las pruebas están escritas pero NO han sido ejecutadas por quien redactó este
documento (no había Flutter disponible). Ejecuta `flutter analyze` y `flutter test` y
revisa el resultado real antes de darlas por superadas.

## 1. Diagnóstico del problema de los rangos

El formulario de rangos (`ui/widgets/thresholds_tab.dart` + `logic/alert_service.dart`)
tenía estos fallos reales:

| # | Fallo | Efecto |
|---|-------|--------|
| 1 | Con los dos campos vacíos el rango se aceptaba y se guardaba como "sin rango" (NULL) | Un campo en blanco BORRABA la configuración del docente sin avisar |
| 2 | La conversión usaba `double.tryParse`, que acepta `NaN`, `Infinity` y notación científica (`1e5`) | `NaN` pasaba todas las comparaciones (todas dan falso) y se guardaba |
| 3 | Los dos rangos se guardaban uno detrás de otro, sin transacción | Un fallo a mitad dejaba la configuración a medias |
| 4 | El permiso del rol solo se comprobaba en la pantalla (ocultando el botón) | Cualquier llamada al servicio podía modificar los rangos |
| 5 | Sin protección contra doble pulsación a nivel de servicio | Dos guardados simultáneos |
| 6 | Errores mostrados por variable, no debajo de cada campo | Mensajes poco claros |

**Sobre "los campos vacíos se guardan como cero":** en el código entregado el campo vacío NO se
convertía en 0 sino en `null` (ver fallo 1: igual de grave, porque se aceptaba). Si en tu proyecto
llegaste a ver un 0 guardado, viene de una versión modificada de ese archivo; con el cambio de
esta revisión ya no existe ninguna ruta que convierta vacío en número.

## 2. Medidas que ya estaban implementadas (verificadas en el código)

- Contraseñas ocultas, correo validado, botón de login bloqueado mientras se envía.
- Tokens en `flutter_secure_storage` (no en SQLite ni en preferencias); se borran al cerrar sesión.
- Una sola renovación de token a la vez (el refresh token rota; dos a la vez cerrarían la sesión).
- Consultas SQLite por Drift o con variables enlazadas; el único texto interpolado en SQL sale de
  enumeraciones fijas (nombre de columna) o de marcas `?`. Sin concatenar texto del usuario.
- Restricciones en la base: NOT NULL, UNIQUE (sin duplicados), CHECK (rangos físicos, mínimo < máximo),
  claves foráneas activas, transacciones en guardado de mediciones, envío, importación y sensores.
- Migraciones que conservan los datos; no existe ninguna operación de borrado de mediciones.
- HTTPS obligatorio en la versión final (`ApiConfig`); la validación de certificados no se desactiva
  en ningún punto (no hay `badCertificateCallback`).
- Tiempos máximos en todas las peticiones; respuestas del servidor validadas antes de usarlas;
  una medición se marca sincronizada solo tras una confirmación válida.
- Sincronización: una a la vez, por tandas, 429 con espera, registros conservados ante errores.
- `android:allowBackup="false"`; sin credenciales ni secretos escritos en el código.

## 3. Medidas corregidas o incorporadas en esta revisión

| Área (doc.) | Cambio | Archivos |
|---|---|---|
| 4.1 / 4.2 Formularios y rangos | Lectura numérica ESTRICTA: vacío/espacios = error (nunca 0), solo dígitos con signo y separador decimal, rechaza letras, símbolos, `NaN`, `Infinity`, exponentes; ambos límites obligatorios; mínimo estrictamente menor que máximo; límites técnicos (-40 a 80 °C, 0 a 100 %); el cero se acepta solo si se escribió. `Form` + `TextFormField` + `validator`, errores bajo cada campo, `TextInputFormatter` y longitud máxima (los filtros NO sustituyen la validación) | `logic/range_input.dart` (nuevo), `ui/widgets/thresholds_tab.dart`, `data/models/threshold.dart` |
| 4.2 / 4.6 Sin guardados a medias | Se valida TODO antes de guardar y se guardan ambas variables en UNA transacción; si falla, la configuración anterior (en base y en memoria) queda intacta; la confirmación solo aparece tras guardar | `logic/alert_service.dart`, `data/local/threshold_repository.dart`, `data/local/drift_threshold_repository.dart` |
| 4.4 Control de acceso | El permiso se comprueba DENTRO del servicio en cada guardado (no solo en la pantalla); por defecto se deniega (mínimo privilegio); rol desconocido = sin permiso | `logic/alert_service.dart`, `ui/home_shell.dart` |
| 4.3 Datos del ESP32 | Tamaño máximo del mensaje, `seq` no negativo, valores finitos, MAC con formato válido (normalizada a mayúsculas). Un valor real fuera del rango agronómico NO se descarta (se guarda y alerta) | `data/esp32/measurement_parser.dart` |
| 4.3 Lectura vieja | Si se pierde la conexión o pasan 20 s sin lectura nueva, el valor se muestra atenuado con un aviso ("no es una medición actual") | `logic/monitoring_controller.dart`, `ui/dashboard_page.dart` |
| 4.13 Estabilidad | Una sola conexión al ESP32 a la vez (sin sondeos duplicados); guardado de rangos sin doble pulsación | `logic/monitoring_controller.dart`, `ui/widgets/thresholds_tab.dart` |
| 4.5 Sesión | Correo y contraseña se validan ANTES de llamar al servidor (el servidor bloquea la cuenta a los 5 intentos fallidos); un solo inicio de sesión a la vez; contraseña máx. 128 caracteres | `logic/session_controller.dart` |
| 4.8 Sincronización | Reintentos automáticos progresivos: 5, 10, 20 y 30 minutos como máximo; sin internet reintenta apenas vuelva la conexión | `logic/sync_service.dart` |
| 4.9 / 4.11 Errores y registros | Registro central `appLog`: en la versión final solo deja el contexto y el tipo de error (nada de SQL, rutas, direcciones ni valores); los fallos de red muestran un mensaje general en la versión final y el detalle técnico solo en desarrollo | `core/app_log.dart` (nuevo) y todos los archivos que usaban `debugPrint` |
| 4.10 Comunicaciones | `network_security_config`: en la versión final SOLO HTTPS, con la única excepción del ESP32 (192.168.4.1); en depuración se permite http a la IP de desarrollo. Se quitó `usesCleartextTraffic="true"`. Las direcciones del servidor se validan (http/https, con servidor, sin usuario ni contraseña dentro de la URL) | `android/app/src/main/res/xml/`, `android/app/src/debug/res/xml/`, `AndroidManifest.xml`, `core/api_config.dart`, `data/remote/server_settings.dart` |
| 4.12 Permisos | El permiso de notificaciones se pide una sola vez (no se insiste si se rechaza) | `logic/notification_service.dart` |

Permisos del manifiesto (todos con uso): `INTERNET` y `ACCESS_NETWORK_STATE` (conexión y elegir red),
`POST_NOTIFICATIONS` (alertas), `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_CONNECTED_DEVICE`
(seguir recibiendo del ESP32 con la pantalla apagada) y `CHANGE_NETWORK_STATE` (requisito de Android 14
para ese tipo de servicio). No se pide ubicación, almacenamiento ni cámara.

## 4. Dependencias

No se incorporó ninguna. Las que ya usa el proyecto: drift, drift_flutter, path_provider,
flutter_local_notifications, flutter_secure_storage, flutter_localizations (SDK); de desarrollo:
drift_dev y build_runner. No pude ejecutar `flutter pub outdated` ni una auditoría de vulnerabilidades:
hazlo en tu equipo (`flutter pub outdated`) y no actualices todo de golpe.

## 5. Pruebas escritas (NO ejecutadas)

| Caso | Dónde |
|---|---|
| CP01-CP10 (vacíos, espacios, letras, mínimo > máximo, iguales, cero, decimales, humedad > 100 y < 0, rango válido) | `test/range_input_test.dart` |
| CP11 (sin permiso), CP18 (doble pulsación), CP19 (error de almacenamiento), sin guardados a medias | `test/alert_service_test.dart`, `test/rules_repository_test.dart` |
| CP12 (medición corrupta), CP13 (válida fuera de rango se acepta) | `test/measurement_parser_test.dart` |
| CP13 (genera alerta), CP14 (misma medición una sola vez) | `test/alert_service_test.dart`, `test/monitoring_controller_test.dart` |
| CP16 (sincronización interrumpida), CP15 (sin internet) | `test/sync_service_test.dart` |
| CP17 (fecha inicial posterior a la final) | `test/history_controller_test.dart` |
| CP20 (cerrar sesión borra credenciales), rol desconocido, doble login | `test/session_controller_test.dart`, `test/auth_service_test.dart` |
| Direcciones del servidor | `test/api_config_test.dart` |

Comandos: `flutter analyze` y `flutter test`. Resultado real: pendiente de ejecutar.

## 6. Limitaciones y medidas NO aplicadas (con motivo)

- **Humedad ambiental:** el documento menciona tres variables, pero el ESP32 solo envía temperatura y
  humedad del suelo, y el esquema y el servidor solo conocen esos dos tipos de sensor. Agregarla exige
  cambiar firmware, base central y backend: fuera de alcance. Las reglas se aplican a las dos vigentes.
- **Cifrado local (SQLCipher):** evaluado y no aplicado. Añade una librería nativa y complejidad de
  migración; los datos son lecturas del cultivo y los tokens ya están en almacén seguro. Se puede
  reconsiderar si los datos pasan a ser sensibles.
- **Pantallas protegidas:** la app abre con la sesión guardada SIN internet (offline-first) y no
  revalida el token en cada pantalla. La autorización real sigue siendo del servidor.
- **Restricción de rutas por rol:** solo hay un área restringida (modificar rangos) y está protegida en
  la pantalla Y en el servicio. No hay navegación a otras funciones administrativas.
- **Crecimiento de la base:** no se borran mediciones antiguas (sería arriesgado con datos pendientes
  de sincronizar). Pendiente definir una política de retención con el docente.
- **Fijación de certificados (pinning):** no aplicada; requiere conocer el certificado definitivo del
  servidor. La validación normal de certificados del sistema está activa.
- **Ofuscación:** es solo un parámetro de compilación, no protege secretos. Para la versión final:
  `flutter build apk --release --obfuscate --split-debug-info=build/symbols --dart-define=API_URL=https://... --dart-define=AUTH_URL=https://...`
  (guarda la carpeta `build/symbols` fuera de GitHub). Los valores de `--dart-define` quedan dentro de
  la app compilada: no pongas ahí ningún secreto.
- **GitHub:** no subir `android/key.properties`, claves de firma, `*.jks`, `.env` ni `build/`.
- **Validación en el servidor:** estas medidas protegen el flujo de la app; no sustituyen la
  autorización ni la validación del backend.
- **Backend:** por lo que se vio, la ruta `/monitoreo/sensores/:id/lecturas` rechaza cualquier `:id`
  (el `ValidationPipe` global convierte el id a número antes del `ParseIdPipe`); se entregó la
  corrección aparte para que la apliques tú. En esta revisión NO se modificó nada del backend.

## 6b. Dirección del servidor

La dirección del servidor ya no se puede cambiar desde la app: está fijada en
`lib/core/api_config.dart`. Se eliminó el cuadro de configuración y el guardado de la IP en el
teléfono (y se borra el valor que dejaron versiones anteriores). Para la versión final deben
usarse direcciones `https://`; con `http://` la app se niega a conectarse (y Android también lo
bloquea, salvo hacia el ESP32).

## 6c. Umbrales solo para el docente

La pestaña «Umbrales» ya no aparece para los estudiantes: la pantalla de alertas les muestra solo
las notificaciones. La pestaña ni siquiera se construye para ellos (no es solo ocultarla), y el
servicio de alertas sigue comprobando el permiso en cada guardado. Ven los umbrales el docente y el
administrador (permiso MONITOREO_CONFIGURAR o rol DOCENTE/ADMINISTRADOR).

## 7. Confirmación

No se modificó el backend, la API, PostgreSQL, el firmware del ESP32 ni la estructura de las tablas
(no hubo migraciones nuevas). Todo el trabajo está en `lib/`, `test/` y `android/` de la app.
