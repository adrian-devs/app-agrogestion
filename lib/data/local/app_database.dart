import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// Archivo generado por Drift. Se crea con:
//   dart run build_runner build
part 'app_database.g.dart';

// Esquema de la base local del celular, declarado con Drift.
// Los nombres Dart (camelCase) se guardan en SQLite como snake_case:
// macAddress -> mac_address, fechaHora -> fecha_hora, etc.

@DataClassName('Dispositivo')
class Dispositivos extends Table {
  IntColumn get id => integer()(); // id del servidor
  TextColumn get nombre => text().nullable()();
  TextColumn get macAddress => text().customConstraint(
      'NOT NULL UNIQUE CHECK (length(mac_address) = 17)')();
  IntColumn get loteId => integer().nullable()();
  TextColumn get loteCodigo => text().nullable()();
  TextColumn get loteNombre => text().nullable()();
  IntColumn get ultimoSeq => integer().nullable()();
  IntColumn get actualizadoEn => integer()(); // segundos Unix

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Sensor')
class Sensores extends Table {
  IntColumn get id => integer()(); // id del servidor
  IntColumn get dispositivoId =>
      integer().references(Dispositivos, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => text().customConstraint(
      "NOT NULL CHECK (tipo IN ('TEMPERATURA', 'HUMEDAD'))")();
  TextColumn get unidad => text().nullable()();
  RealColumn get umbralMin => real().nullable()();
  RealColumn get umbralMax => real().nullable()();
  IntColumn get umbralesPendientes => integer()
      .withDefault(const Constant(0))
      .customConstraint(
          'NOT NULL DEFAULT 0 CHECK (umbrales_pendientes IN (0, 1))')();
  IntColumn get actualizadoEn => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'UNIQUE (dispositivo_id, tipo)',
        'CHECK (umbral_min IS NULL OR umbral_max IS NULL '
            'OR umbral_min < umbral_max)',
      ];
}

@DataClassName('Medicion')
class Mediciones extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dispositivoId =>
      integer().references(Dispositivos, #id, onDelete: KeyAction.cascade)();
  RealColumn get temperatura => real().nullable().customConstraint(
      'CHECK (temperatura BETWEEN -99999999.99 AND 99999999.99)')();
  RealColumn get humedadSuelo => real()
      .nullable()
      .customConstraint('CHECK (humedad_suelo BETWEEN 0 AND 100)')();
  IntColumn get fechaHora => integer()
      .customConstraint('NOT NULL CHECK (fecha_hora > 0)')(); // segundos UTC
  IntColumn get estadoSync => integer()
      .withDefault(const Constant(0))
      .customConstraint(
          'NOT NULL DEFAULT 0 CHECK (estado_sync IN (0, 1, 2))')();
  TextColumn get motivoRechazo => text().nullable()();

  @override
  List<String> get customConstraints => [
        // No guardar dos veces la misma medición en el mismo segundo.
        'UNIQUE (dispositivo_id, fecha_hora)',
        // Una medición sin ningún valor no sirve.
        'CHECK (temperatura IS NOT NULL OR humedad_suelo IS NOT NULL)',
      ];
}

@DataClassName('Alerta')
class Alertas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dispositivoId =>
      integer().references(Dispositivos, #id, onDelete: KeyAction.cascade)();
  TextColumn get variable => text().customConstraint(
      "NOT NULL CHECK (variable IN ('TEMPERATURA', 'HUMEDAD'))")();
  TextColumn get anomalia => text().customConstraint(
      "NOT NULL CHECK (anomalia IN ('INFERIOR', 'SUPERIOR'))")();
  RealColumn get valor => real()(); // valor registrado
  RealColumn get limite => real()(); // límite que se incumplió
  IntColumn get detectadaEn => integer()
      .customConstraint('NOT NULL CHECK (detectada_en > 0)')(); // segundos UTC
  IntColumn get resueltaEn => integer().nullable()(); // null = vigente
  IntColumn get leida => integer()
      .withDefault(const Constant(0))
      .customConstraint('NOT NULL DEFAULT 0 CHECK (leida IN (0, 1))')();
  IntColumn get estadoSync => integer()
      .withDefault(const Constant(0))
      .customConstraint(
          'NOT NULL DEFAULT 0 CHECK (estado_sync IN (0, 1, 2))')();
}

@DriftDatabase(tables: [Dispositivos, Sensores, Mediciones, Alertas])
class AppDatabase extends _$AppDatabase {
  /// En la app se usa la base real; en pruebas se pasa una en memoria.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'agrogestion'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          // Solo surte efecto antes de crear la primera tabla.
          await customStatement('PRAGMA auto_vacuum = INCREMENTAL');
          await m.createAll();
          // Cola de envío: indexa solo lo pendiente de sincronizar.
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_mediciones_pendientes '
              'ON mediciones (id) WHERE estado_sync = 0');
          await _createAlertIndexes();
        },
        onUpgrade: (m, from, to) async {
          // v1 -> v2: se agrega la tabla de alertas. No se toca ninguna
          // tabla existente, así que las mediciones guardadas se conservan.
          if (from < 2) {
            await m.createTable(alertas);
            await _createAlertIndexes();
          }
        },
        beforeOpen: (details) async {
          // SQLite lo trae apagado; debe activarse en cada conexión.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createAlertIndexes() async {
    // Como máximo UNA alerta vigente por variable y dispositivo: la base
    // misma impide alertas repetidas mientras la anomalía persiste.
    await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_alertas_vigente '
        'ON alertas (dispositivo_id, variable) WHERE resuelta_en IS NULL');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_alertas_fecha '
        'ON alertas (detectada_en DESC)');
  }
}
