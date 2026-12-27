// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DispositivosTable extends Dispositivos
    with TableInfo<$DispositivosTable, Dispositivo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DispositivosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _macAddressMeta = const VerificationMeta(
    'macAddress',
  );
  @override
  late final GeneratedColumn<String> macAddress = GeneratedColumn<String>(
    'mac_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (length(mac_address) = 17)',
  );
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<int> loteId = GeneratedColumn<int>(
    'lote_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loteCodigoMeta = const VerificationMeta(
    'loteCodigo',
  );
  @override
  late final GeneratedColumn<String> loteCodigo = GeneratedColumn<String>(
    'lote_codigo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loteNombreMeta = const VerificationMeta(
    'loteNombre',
  );
  @override
  late final GeneratedColumn<String> loteNombre = GeneratedColumn<String>(
    'lote_nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultimoSeqMeta = const VerificationMeta(
    'ultimoSeq',
  );
  @override
  late final GeneratedColumn<int> ultimoSeq = GeneratedColumn<int>(
    'ultimo_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    macAddress,
    loteId,
    loteCodigo,
    loteNombre,
    ultimoSeq,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dispositivos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dispositivo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    }
    if (data.containsKey('mac_address')) {
      context.handle(
        _macAddressMeta,
        macAddress.isAcceptableOrUnknown(data['mac_address']!, _macAddressMeta),
      );
    } else if (isInserting) {
      context.missing(_macAddressMeta);
    }
    if (data.containsKey('lote_id')) {
      context.handle(
        _loteIdMeta,
        loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta),
      );
    }
    if (data.containsKey('lote_codigo')) {
      context.handle(
        _loteCodigoMeta,
        loteCodigo.isAcceptableOrUnknown(data['lote_codigo']!, _loteCodigoMeta),
      );
    }
    if (data.containsKey('lote_nombre')) {
      context.handle(
        _loteNombreMeta,
        loteNombre.isAcceptableOrUnknown(data['lote_nombre']!, _loteNombreMeta),
      );
    }
    if (data.containsKey('ultimo_seq')) {
      context.handle(
        _ultimoSeqMeta,
        ultimoSeq.isAcceptableOrUnknown(data['ultimo_seq']!, _ultimoSeqMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dispositivo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dispositivo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      ),
      macAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mac_address'],
      )!,
      loteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lote_id'],
      ),
      loteCodigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lote_codigo'],
      ),
      loteNombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lote_nombre'],
      ),
      ultimoSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ultimo_seq'],
      ),
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $DispositivosTable createAlias(String alias) {
    return $DispositivosTable(attachedDatabase, alias);
  }
}

class Dispositivo extends DataClass implements Insertable<Dispositivo> {
  final int id;
  final String? nombre;
  final String macAddress;
  final int? loteId;
  final String? loteCodigo;
  final String? loteNombre;
  final int? ultimoSeq;
  final int actualizadoEn;
  const Dispositivo({
    required this.id,
    this.nombre,
    required this.macAddress,
    this.loteId,
    this.loteCodigo,
    this.loteNombre,
    this.ultimoSeq,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || nombre != null) {
      map['nombre'] = Variable<String>(nombre);
    }
    map['mac_address'] = Variable<String>(macAddress);
    if (!nullToAbsent || loteId != null) {
      map['lote_id'] = Variable<int>(loteId);
    }
    if (!nullToAbsent || loteCodigo != null) {
      map['lote_codigo'] = Variable<String>(loteCodigo);
    }
    if (!nullToAbsent || loteNombre != null) {
      map['lote_nombre'] = Variable<String>(loteNombre);
    }
    if (!nullToAbsent || ultimoSeq != null) {
      map['ultimo_seq'] = Variable<int>(ultimoSeq);
    }
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    return map;
  }

  DispositivosCompanion toCompanion(bool nullToAbsent) {
    return DispositivosCompanion(
      id: Value(id),
      nombre: nombre == null && nullToAbsent
          ? const Value.absent()
          : Value(nombre),
      macAddress: Value(macAddress),
      loteId: loteId == null && nullToAbsent
          ? const Value.absent()
          : Value(loteId),
      loteCodigo: loteCodigo == null && nullToAbsent
          ? const Value.absent()
          : Value(loteCodigo),
      loteNombre: loteNombre == null && nullToAbsent
          ? const Value.absent()
          : Value(loteNombre),
      ultimoSeq: ultimoSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoSeq),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory Dispositivo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dispositivo(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String?>(json['nombre']),
      macAddress: serializer.fromJson<String>(json['macAddress']),
      loteId: serializer.fromJson<int?>(json['loteId']),
      loteCodigo: serializer.fromJson<String?>(json['loteCodigo']),
      loteNombre: serializer.fromJson<String?>(json['loteNombre']),
      ultimoSeq: serializer.fromJson<int?>(json['ultimoSeq']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String?>(nombre),
      'macAddress': serializer.toJson<String>(macAddress),
      'loteId': serializer.toJson<int?>(loteId),
      'loteCodigo': serializer.toJson<String?>(loteCodigo),
      'loteNombre': serializer.toJson<String?>(loteNombre),
      'ultimoSeq': serializer.toJson<int?>(ultimoSeq),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
    };
  }

  Dispositivo copyWith({
    int? id,
    Value<String?> nombre = const Value.absent(),
    String? macAddress,
    Value<int?> loteId = const Value.absent(),
    Value<String?> loteCodigo = const Value.absent(),
    Value<String?> loteNombre = const Value.absent(),
    Value<int?> ultimoSeq = const Value.absent(),
    int? actualizadoEn,
  }) => Dispositivo(
    id: id ?? this.id,
    nombre: nombre.present ? nombre.value : this.nombre,
    macAddress: macAddress ?? this.macAddress,
    loteId: loteId.present ? loteId.value : this.loteId,
    loteCodigo: loteCodigo.present ? loteCodigo.value : this.loteCodigo,
    loteNombre: loteNombre.present ? loteNombre.value : this.loteNombre,
    ultimoSeq: ultimoSeq.present ? ultimoSeq.value : this.ultimoSeq,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  Dispositivo copyWithCompanion(DispositivosCompanion data) {
    return Dispositivo(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      macAddress: data.macAddress.present
          ? data.macAddress.value
          : this.macAddress,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
      loteCodigo: data.loteCodigo.present
          ? data.loteCodigo.value
          : this.loteCodigo,
      loteNombre: data.loteNombre.present
          ? data.loteNombre.value
          : this.loteNombre,
      ultimoSeq: data.ultimoSeq.present ? data.ultimoSeq.value : this.ultimoSeq,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dispositivo(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('macAddress: $macAddress, ')
          ..write('loteId: $loteId, ')
          ..write('loteCodigo: $loteCodigo, ')
          ..write('loteNombre: $loteNombre, ')
          ..write('ultimoSeq: $ultimoSeq, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    macAddress,
    loteId,
    loteCodigo,
    loteNombre,
    ultimoSeq,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dispositivo &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.macAddress == this.macAddress &&
          other.loteId == this.loteId &&
          other.loteCodigo == this.loteCodigo &&
          other.loteNombre == this.loteNombre &&
          other.ultimoSeq == this.ultimoSeq &&
          other.actualizadoEn == this.actualizadoEn);
}

class DispositivosCompanion extends UpdateCompanion<Dispositivo> {
  final Value<int> id;
  final Value<String?> nombre;
  final Value<String> macAddress;
  final Value<int?> loteId;
  final Value<String?> loteCodigo;
  final Value<String?> loteNombre;
  final Value<int?> ultimoSeq;
  final Value<int> actualizadoEn;
  const DispositivosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.macAddress = const Value.absent(),
    this.loteId = const Value.absent(),
    this.loteCodigo = const Value.absent(),
    this.loteNombre = const Value.absent(),
    this.ultimoSeq = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  });
  DispositivosCompanion.insert({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    required String macAddress,
    this.loteId = const Value.absent(),
    this.loteCodigo = const Value.absent(),
    this.loteNombre = const Value.absent(),
    this.ultimoSeq = const Value.absent(),
    required int actualizadoEn,
  }) : macAddress = Value(macAddress),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<Dispositivo> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? macAddress,
    Expression<int>? loteId,
    Expression<String>? loteCodigo,
    Expression<String>? loteNombre,
    Expression<int>? ultimoSeq,
    Expression<int>? actualizadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (macAddress != null) 'mac_address': macAddress,
      if (loteId != null) 'lote_id': loteId,
      if (loteCodigo != null) 'lote_codigo': loteCodigo,
      if (loteNombre != null) 'lote_nombre': loteNombre,
      if (ultimoSeq != null) 'ultimo_seq': ultimoSeq,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
    });
  }

  DispositivosCompanion copyWith({
    Value<int>? id,
    Value<String?>? nombre,
    Value<String>? macAddress,
    Value<int?>? loteId,
    Value<String?>? loteCodigo,
    Value<String?>? loteNombre,
    Value<int?>? ultimoSeq,
    Value<int>? actualizadoEn,
  }) {
    return DispositivosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      macAddress: macAddress ?? this.macAddress,
      loteId: loteId ?? this.loteId,
      loteCodigo: loteCodigo ?? this.loteCodigo,
      loteNombre: loteNombre ?? this.loteNombre,
      ultimoSeq: ultimoSeq ?? this.ultimoSeq,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (macAddress.present) {
      map['mac_address'] = Variable<String>(macAddress.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<int>(loteId.value);
    }
    if (loteCodigo.present) {
      map['lote_codigo'] = Variable<String>(loteCodigo.value);
    }
    if (loteNombre.present) {
      map['lote_nombre'] = Variable<String>(loteNombre.value);
    }
    if (ultimoSeq.present) {
      map['ultimo_seq'] = Variable<int>(ultimoSeq.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DispositivosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('macAddress: $macAddress, ')
          ..write('loteId: $loteId, ')
          ..write('loteCodigo: $loteCodigo, ')
          ..write('loteNombre: $loteNombre, ')
          ..write('ultimoSeq: $ultimoSeq, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }
}

class $SensoresTable extends Sensores with TableInfo<$SensoresTable, Sensor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SensoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<int> dispositivoId = GeneratedColumn<int>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dispositivos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (tipo IN (\'TEMPERATURA\', \'HUMEDAD\'))',
  );
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
    'unidad',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _umbralMinMeta = const VerificationMeta(
    'umbralMin',
  );
  @override
  late final GeneratedColumn<double> umbralMin = GeneratedColumn<double>(
    'umbral_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _umbralMaxMeta = const VerificationMeta(
    'umbralMax',
  );
  @override
  late final GeneratedColumn<double> umbralMax = GeneratedColumn<double>(
    'umbral_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _umbralesPendientesMeta =
      const VerificationMeta('umbralesPendientes');
  @override
  late final GeneratedColumn<int> umbralesPendientes = GeneratedColumn<int>(
    'umbrales_pendientes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 0 CHECK (umbrales_pendientes IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dispositivoId,
    tipo,
    unidad,
    umbralMin,
    umbralMax,
    umbralesPendientes,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sensores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sensor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(
        _unidadMeta,
        unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta),
      );
    }
    if (data.containsKey('umbral_min')) {
      context.handle(
        _umbralMinMeta,
        umbralMin.isAcceptableOrUnknown(data['umbral_min']!, _umbralMinMeta),
      );
    }
    if (data.containsKey('umbral_max')) {
      context.handle(
        _umbralMaxMeta,
        umbralMax.isAcceptableOrUnknown(data['umbral_max']!, _umbralMaxMeta),
      );
    }
    if (data.containsKey('umbrales_pendientes')) {
      context.handle(
        _umbralesPendientesMeta,
        umbralesPendientes.isAcceptableOrUnknown(
          data['umbrales_pendientes']!,
          _umbralesPendientesMeta,
        ),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sensor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sensor(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      unidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidad'],
      ),
      umbralMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}umbral_min'],
      ),
      umbralMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}umbral_max'],
      ),
      umbralesPendientes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}umbrales_pendientes'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $SensoresTable createAlias(String alias) {
    return $SensoresTable(attachedDatabase, alias);
  }
}

class Sensor extends DataClass implements Insertable<Sensor> {
  final int id;
  final int dispositivoId;
  final String tipo;
  final String? unidad;
  final double? umbralMin;
  final double? umbralMax;
  final int umbralesPendientes;
  final int actualizadoEn;
  const Sensor({
    required this.id,
    required this.dispositivoId,
    required this.tipo,
    this.unidad,
    this.umbralMin,
    this.umbralMax,
    required this.umbralesPendientes,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dispositivo_id'] = Variable<int>(dispositivoId);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || unidad != null) {
      map['unidad'] = Variable<String>(unidad);
    }
    if (!nullToAbsent || umbralMin != null) {
      map['umbral_min'] = Variable<double>(umbralMin);
    }
    if (!nullToAbsent || umbralMax != null) {
      map['umbral_max'] = Variable<double>(umbralMax);
    }
    map['umbrales_pendientes'] = Variable<int>(umbralesPendientes);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    return map;
  }

  SensoresCompanion toCompanion(bool nullToAbsent) {
    return SensoresCompanion(
      id: Value(id),
      dispositivoId: Value(dispositivoId),
      tipo: Value(tipo),
      unidad: unidad == null && nullToAbsent
          ? const Value.absent()
          : Value(unidad),
      umbralMin: umbralMin == null && nullToAbsent
          ? const Value.absent()
          : Value(umbralMin),
      umbralMax: umbralMax == null && nullToAbsent
          ? const Value.absent()
          : Value(umbralMax),
      umbralesPendientes: Value(umbralesPendientes),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory Sensor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sensor(
      id: serializer.fromJson<int>(json['id']),
      dispositivoId: serializer.fromJson<int>(json['dispositivoId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      unidad: serializer.fromJson<String?>(json['unidad']),
      umbralMin: serializer.fromJson<double?>(json['umbralMin']),
      umbralMax: serializer.fromJson<double?>(json['umbralMax']),
      umbralesPendientes: serializer.fromJson<int>(json['umbralesPendientes']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dispositivoId': serializer.toJson<int>(dispositivoId),
      'tipo': serializer.toJson<String>(tipo),
      'unidad': serializer.toJson<String?>(unidad),
      'umbralMin': serializer.toJson<double?>(umbralMin),
      'umbralMax': serializer.toJson<double?>(umbralMax),
      'umbralesPendientes': serializer.toJson<int>(umbralesPendientes),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
    };
  }

  Sensor copyWith({
    int? id,
    int? dispositivoId,
    String? tipo,
    Value<String?> unidad = const Value.absent(),
    Value<double?> umbralMin = const Value.absent(),
    Value<double?> umbralMax = const Value.absent(),
    int? umbralesPendientes,
    int? actualizadoEn,
  }) => Sensor(
    id: id ?? this.id,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    tipo: tipo ?? this.tipo,
    unidad: unidad.present ? unidad.value : this.unidad,
    umbralMin: umbralMin.present ? umbralMin.value : this.umbralMin,
    umbralMax: umbralMax.present ? umbralMax.value : this.umbralMax,
    umbralesPendientes: umbralesPendientes ?? this.umbralesPendientes,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  Sensor copyWithCompanion(SensoresCompanion data) {
    return Sensor(
      id: data.id.present ? data.id.value : this.id,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      umbralMin: data.umbralMin.present ? data.umbralMin.value : this.umbralMin,
      umbralMax: data.umbralMax.present ? data.umbralMax.value : this.umbralMax,
      umbralesPendientes: data.umbralesPendientes.present
          ? data.umbralesPendientes.value
          : this.umbralesPendientes,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sensor(')
          ..write('id: $id, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('tipo: $tipo, ')
          ..write('unidad: $unidad, ')
          ..write('umbralMin: $umbralMin, ')
          ..write('umbralMax: $umbralMax, ')
          ..write('umbralesPendientes: $umbralesPendientes, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dispositivoId,
    tipo,
    unidad,
    umbralMin,
    umbralMax,
    umbralesPendientes,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sensor &&
          other.id == this.id &&
          other.dispositivoId == this.dispositivoId &&
          other.tipo == this.tipo &&
          other.unidad == this.unidad &&
          other.umbralMin == this.umbralMin &&
          other.umbralMax == this.umbralMax &&
          other.umbralesPendientes == this.umbralesPendientes &&
          other.actualizadoEn == this.actualizadoEn);
}

class SensoresCompanion extends UpdateCompanion<Sensor> {
  final Value<int> id;
  final Value<int> dispositivoId;
  final Value<String> tipo;
  final Value<String?> unidad;
  final Value<double?> umbralMin;
  final Value<double?> umbralMax;
  final Value<int> umbralesPendientes;
  final Value<int> actualizadoEn;
  const SensoresCompanion({
    this.id = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.unidad = const Value.absent(),
    this.umbralMin = const Value.absent(),
    this.umbralMax = const Value.absent(),
    this.umbralesPendientes = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  });
  SensoresCompanion.insert({
    this.id = const Value.absent(),
    required int dispositivoId,
    required String tipo,
    this.unidad = const Value.absent(),
    this.umbralMin = const Value.absent(),
    this.umbralMax = const Value.absent(),
    this.umbralesPendientes = const Value.absent(),
    required int actualizadoEn,
  }) : dispositivoId = Value(dispositivoId),
       tipo = Value(tipo),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<Sensor> custom({
    Expression<int>? id,
    Expression<int>? dispositivoId,
    Expression<String>? tipo,
    Expression<String>? unidad,
    Expression<double>? umbralMin,
    Expression<double>? umbralMax,
    Expression<int>? umbralesPendientes,
    Expression<int>? actualizadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (tipo != null) 'tipo': tipo,
      if (unidad != null) 'unidad': unidad,
      if (umbralMin != null) 'umbral_min': umbralMin,
      if (umbralMax != null) 'umbral_max': umbralMax,
      if (umbralesPendientes != null) 'umbrales_pendientes': umbralesPendientes,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
    });
  }

  SensoresCompanion copyWith({
    Value<int>? id,
    Value<int>? dispositivoId,
    Value<String>? tipo,
    Value<String?>? unidad,
    Value<double?>? umbralMin,
    Value<double?>? umbralMax,
    Value<int>? umbralesPendientes,
    Value<int>? actualizadoEn,
  }) {
    return SensoresCompanion(
      id: id ?? this.id,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      tipo: tipo ?? this.tipo,
      unidad: unidad ?? this.unidad,
      umbralMin: umbralMin ?? this.umbralMin,
      umbralMax: umbralMax ?? this.umbralMax,
      umbralesPendientes: umbralesPendientes ?? this.umbralesPendientes,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<int>(dispositivoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (umbralMin.present) {
      map['umbral_min'] = Variable<double>(umbralMin.value);
    }
    if (umbralMax.present) {
      map['umbral_max'] = Variable<double>(umbralMax.value);
    }
    if (umbralesPendientes.present) {
      map['umbrales_pendientes'] = Variable<int>(umbralesPendientes.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensoresCompanion(')
          ..write('id: $id, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('tipo: $tipo, ')
          ..write('unidad: $unidad, ')
          ..write('umbralMin: $umbralMin, ')
          ..write('umbralMax: $umbralMax, ')
          ..write('umbralesPendientes: $umbralesPendientes, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }
}

class $MedicionesTable extends Mediciones
    with TableInfo<$MedicionesTable, Medicion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<int> dispositivoId = GeneratedColumn<int>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dispositivos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _temperaturaMeta = const VerificationMeta(
    'temperatura',
  );
  @override
  late final GeneratedColumn<double> temperatura = GeneratedColumn<double>(
    'temperatura',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (temperatura BETWEEN -99999999.99 AND 99999999.99)',
  );
  static const VerificationMeta _humedadSueloMeta = const VerificationMeta(
    'humedadSuelo',
  );
  @override
  late final GeneratedColumn<double> humedadSuelo = GeneratedColumn<double>(
    'humedad_suelo',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (humedad_suelo BETWEEN 0 AND 100)',
  );
  static const VerificationMeta _fechaHoraMeta = const VerificationMeta(
    'fechaHora',
  );
  @override
  late final GeneratedColumn<int> fechaHora = GeneratedColumn<int>(
    'fecha_hora',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (fecha_hora > 0)',
  );
  static const VerificationMeta _estadoSyncMeta = const VerificationMeta(
    'estadoSync',
  );
  @override
  late final GeneratedColumn<int> estadoSync = GeneratedColumn<int>(
    'estado_sync',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (estado_sync IN (0, 1, 2))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _motivoRechazoMeta = const VerificationMeta(
    'motivoRechazo',
  );
  @override
  late final GeneratedColumn<String> motivoRechazo = GeneratedColumn<String>(
    'motivo_rechazo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dispositivoId,
    temperatura,
    humedadSuelo,
    fechaHora,
    estadoSync,
    motivoRechazo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mediciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medicion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('temperatura')) {
      context.handle(
        _temperaturaMeta,
        temperatura.isAcceptableOrUnknown(
          data['temperatura']!,
          _temperaturaMeta,
        ),
      );
    }
    if (data.containsKey('humedad_suelo')) {
      context.handle(
        _humedadSueloMeta,
        humedadSuelo.isAcceptableOrUnknown(
          data['humedad_suelo']!,
          _humedadSueloMeta,
        ),
      );
    }
    if (data.containsKey('fecha_hora')) {
      context.handle(
        _fechaHoraMeta,
        fechaHora.isAcceptableOrUnknown(data['fecha_hora']!, _fechaHoraMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaHoraMeta);
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
        _estadoSyncMeta,
        estadoSync.isAcceptableOrUnknown(data['estado_sync']!, _estadoSyncMeta),
      );
    }
    if (data.containsKey('motivo_rechazo')) {
      context.handle(
        _motivoRechazoMeta,
        motivoRechazo.isAcceptableOrUnknown(
          data['motivo_rechazo']!,
          _motivoRechazoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medicion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medicion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      temperatura: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperatura'],
      ),
      humedadSuelo: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}humedad_suelo'],
      ),
      fechaHora: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha_hora'],
      )!,
      estadoSync: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estado_sync'],
      )!,
      motivoRechazo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_rechazo'],
      ),
    );
  }

  @override
  $MedicionesTable createAlias(String alias) {
    return $MedicionesTable(attachedDatabase, alias);
  }
}

class Medicion extends DataClass implements Insertable<Medicion> {
  final int id;
  final int dispositivoId;
  final double? temperatura;
  final double? humedadSuelo;
  final int fechaHora;
  final int estadoSync;
  final String? motivoRechazo;
  const Medicion({
    required this.id,
    required this.dispositivoId,
    this.temperatura,
    this.humedadSuelo,
    required this.fechaHora,
    required this.estadoSync,
    this.motivoRechazo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dispositivo_id'] = Variable<int>(dispositivoId);
    if (!nullToAbsent || temperatura != null) {
      map['temperatura'] = Variable<double>(temperatura);
    }
    if (!nullToAbsent || humedadSuelo != null) {
      map['humedad_suelo'] = Variable<double>(humedadSuelo);
    }
    map['fecha_hora'] = Variable<int>(fechaHora);
    map['estado_sync'] = Variable<int>(estadoSync);
    if (!nullToAbsent || motivoRechazo != null) {
      map['motivo_rechazo'] = Variable<String>(motivoRechazo);
    }
    return map;
  }

  MedicionesCompanion toCompanion(bool nullToAbsent) {
    return MedicionesCompanion(
      id: Value(id),
      dispositivoId: Value(dispositivoId),
      temperatura: temperatura == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatura),
      humedadSuelo: humedadSuelo == null && nullToAbsent
          ? const Value.absent()
          : Value(humedadSuelo),
      fechaHora: Value(fechaHora),
      estadoSync: Value(estadoSync),
      motivoRechazo: motivoRechazo == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoRechazo),
    );
  }

  factory Medicion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medicion(
      id: serializer.fromJson<int>(json['id']),
      dispositivoId: serializer.fromJson<int>(json['dispositivoId']),
      temperatura: serializer.fromJson<double?>(json['temperatura']),
      humedadSuelo: serializer.fromJson<double?>(json['humedadSuelo']),
      fechaHora: serializer.fromJson<int>(json['fechaHora']),
      estadoSync: serializer.fromJson<int>(json['estadoSync']),
      motivoRechazo: serializer.fromJson<String?>(json['motivoRechazo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dispositivoId': serializer.toJson<int>(dispositivoId),
      'temperatura': serializer.toJson<double?>(temperatura),
      'humedadSuelo': serializer.toJson<double?>(humedadSuelo),
      'fechaHora': serializer.toJson<int>(fechaHora),
      'estadoSync': serializer.toJson<int>(estadoSync),
      'motivoRechazo': serializer.toJson<String?>(motivoRechazo),
    };
  }

  Medicion copyWith({
    int? id,
    int? dispositivoId,
    Value<double?> temperatura = const Value.absent(),
    Value<double?> humedadSuelo = const Value.absent(),
    int? fechaHora,
    int? estadoSync,
    Value<String?> motivoRechazo = const Value.absent(),
  }) => Medicion(
    id: id ?? this.id,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    temperatura: temperatura.present ? temperatura.value : this.temperatura,
    humedadSuelo: humedadSuelo.present ? humedadSuelo.value : this.humedadSuelo,
    fechaHora: fechaHora ?? this.fechaHora,
    estadoSync: estadoSync ?? this.estadoSync,
    motivoRechazo: motivoRechazo.present
        ? motivoRechazo.value
        : this.motivoRechazo,
  );
  Medicion copyWithCompanion(MedicionesCompanion data) {
    return Medicion(
      id: data.id.present ? data.id.value : this.id,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      temperatura: data.temperatura.present
          ? data.temperatura.value
          : this.temperatura,
      humedadSuelo: data.humedadSuelo.present
          ? data.humedadSuelo.value
          : this.humedadSuelo,
      fechaHora: data.fechaHora.present ? data.fechaHora.value : this.fechaHora,
      estadoSync: data.estadoSync.present
          ? data.estadoSync.value
          : this.estadoSync,
      motivoRechazo: data.motivoRechazo.present
          ? data.motivoRechazo.value
          : this.motivoRechazo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medicion(')
          ..write('id: $id, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('temperatura: $temperatura, ')
          ..write('humedadSuelo: $humedadSuelo, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('motivoRechazo: $motivoRechazo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dispositivoId,
    temperatura,
    humedadSuelo,
    fechaHora,
    estadoSync,
    motivoRechazo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medicion &&
          other.id == this.id &&
          other.dispositivoId == this.dispositivoId &&
          other.temperatura == this.temperatura &&
          other.humedadSuelo == this.humedadSuelo &&
          other.fechaHora == this.fechaHora &&
          other.estadoSync == this.estadoSync &&
          other.motivoRechazo == this.motivoRechazo);
}

class MedicionesCompanion extends UpdateCompanion<Medicion> {
  final Value<int> id;
  final Value<int> dispositivoId;
  final Value<double?> temperatura;
  final Value<double?> humedadSuelo;
  final Value<int> fechaHora;
  final Value<int> estadoSync;
  final Value<String?> motivoRechazo;
  const MedicionesCompanion({
    this.id = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.temperatura = const Value.absent(),
    this.humedadSuelo = const Value.absent(),
    this.fechaHora = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
  });
  MedicionesCompanion.insert({
    this.id = const Value.absent(),
    required int dispositivoId,
    this.temperatura = const Value.absent(),
    this.humedadSuelo = const Value.absent(),
    required int fechaHora,
    this.estadoSync = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
  }) : dispositivoId = Value(dispositivoId),
       fechaHora = Value(fechaHora);
  static Insertable<Medicion> custom({
    Expression<int>? id,
    Expression<int>? dispositivoId,
    Expression<double>? temperatura,
    Expression<double>? humedadSuelo,
    Expression<int>? fechaHora,
    Expression<int>? estadoSync,
    Expression<String>? motivoRechazo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (temperatura != null) 'temperatura': temperatura,
      if (humedadSuelo != null) 'humedad_suelo': humedadSuelo,
      if (fechaHora != null) 'fecha_hora': fechaHora,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (motivoRechazo != null) 'motivo_rechazo': motivoRechazo,
    });
  }

  MedicionesCompanion copyWith({
    Value<int>? id,
    Value<int>? dispositivoId,
    Value<double?>? temperatura,
    Value<double?>? humedadSuelo,
    Value<int>? fechaHora,
    Value<int>? estadoSync,
    Value<String?>? motivoRechazo,
  }) {
    return MedicionesCompanion(
      id: id ?? this.id,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      temperatura: temperatura ?? this.temperatura,
      humedadSuelo: humedadSuelo ?? this.humedadSuelo,
      fechaHora: fechaHora ?? this.fechaHora,
      estadoSync: estadoSync ?? this.estadoSync,
      motivoRechazo: motivoRechazo ?? this.motivoRechazo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<int>(dispositivoId.value);
    }
    if (temperatura.present) {
      map['temperatura'] = Variable<double>(temperatura.value);
    }
    if (humedadSuelo.present) {
      map['humedad_suelo'] = Variable<double>(humedadSuelo.value);
    }
    if (fechaHora.present) {
      map['fecha_hora'] = Variable<int>(fechaHora.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<int>(estadoSync.value);
    }
    if (motivoRechazo.present) {
      map['motivo_rechazo'] = Variable<String>(motivoRechazo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicionesCompanion(')
          ..write('id: $id, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('temperatura: $temperatura, ')
          ..write('humedadSuelo: $humedadSuelo, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('motivoRechazo: $motivoRechazo')
          ..write(')'))
        .toString();
  }
}

class $AlertasTable extends Alertas with TableInfo<$AlertasTable, Alerta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<int> dispositivoId = GeneratedColumn<int>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dispositivos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (variable IN (\'TEMPERATURA\', \'HUMEDAD\'))',
  );
  static const VerificationMeta _anomaliaMeta = const VerificationMeta(
    'anomalia',
  );
  @override
  late final GeneratedColumn<String> anomalia = GeneratedColumn<String>(
    'anomalia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (anomalia IN (\'INFERIOR\', \'SUPERIOR\'))',
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<double> valor = GeneratedColumn<double>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limiteMeta = const VerificationMeta('limite');
  @override
  late final GeneratedColumn<double> limite = GeneratedColumn<double>(
    'limite',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectadaEnMeta = const VerificationMeta(
    'detectadaEn',
  );
  @override
  late final GeneratedColumn<int> detectadaEn = GeneratedColumn<int>(
    'detectada_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (detectada_en > 0)',
  );
  static const VerificationMeta _resueltaEnMeta = const VerificationMeta(
    'resueltaEn',
  );
  @override
  late final GeneratedColumn<int> resueltaEn = GeneratedColumn<int>(
    'resuelta_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leidaMeta = const VerificationMeta('leida');
  @override
  late final GeneratedColumn<int> leida = GeneratedColumn<int>(
    'leida',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (leida IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _estadoSyncMeta = const VerificationMeta(
    'estadoSync',
  );
  @override
  late final GeneratedColumn<int> estadoSync = GeneratedColumn<int>(
    'estado_sync',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (estado_sync IN (0, 1, 2))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dispositivoId,
    variable,
    anomalia,
    valor,
    limite,
    detectadaEn,
    resueltaEn,
    leida,
    estadoSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alertas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alerta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    } else if (isInserting) {
      context.missing(_variableMeta);
    }
    if (data.containsKey('anomalia')) {
      context.handle(
        _anomaliaMeta,
        anomalia.isAcceptableOrUnknown(data['anomalia']!, _anomaliaMeta),
      );
    } else if (isInserting) {
      context.missing(_anomaliaMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('limite')) {
      context.handle(
        _limiteMeta,
        limite.isAcceptableOrUnknown(data['limite']!, _limiteMeta),
      );
    } else if (isInserting) {
      context.missing(_limiteMeta);
    }
    if (data.containsKey('detectada_en')) {
      context.handle(
        _detectadaEnMeta,
        detectadaEn.isAcceptableOrUnknown(
          data['detectada_en']!,
          _detectadaEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_detectadaEnMeta);
    }
    if (data.containsKey('resuelta_en')) {
      context.handle(
        _resueltaEnMeta,
        resueltaEn.isAcceptableOrUnknown(data['resuelta_en']!, _resueltaEnMeta),
      );
    }
    if (data.containsKey('leida')) {
      context.handle(
        _leidaMeta,
        leida.isAcceptableOrUnknown(data['leida']!, _leidaMeta),
      );
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
        _estadoSyncMeta,
        estadoSync.isAcceptableOrUnknown(data['estado_sync']!, _estadoSyncMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Alerta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alerta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      )!,
      anomalia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anomalia'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valor'],
      )!,
      limite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}limite'],
      )!,
      detectadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}detectada_en'],
      )!,
      resueltaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resuelta_en'],
      ),
      leida: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leida'],
      )!,
      estadoSync: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estado_sync'],
      )!,
    );
  }

  @override
  $AlertasTable createAlias(String alias) {
    return $AlertasTable(attachedDatabase, alias);
  }
}

class Alerta extends DataClass implements Insertable<Alerta> {
  final int id;
  final int dispositivoId;
  final String variable;
  final String anomalia;
  final double valor;
  final double limite;
  final int detectadaEn;
  final int? resueltaEn;
  final int leida;
  final int estadoSync;
  const Alerta({
    required this.id,
    required this.dispositivoId,
    required this.variable,
    required this.anomalia,
    required this.valor,
    required this.limite,
    required this.detectadaEn,
    this.resueltaEn,
    required this.leida,
    required this.estadoSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dispositivo_id'] = Variable<int>(dispositivoId);
    map['variable'] = Variable<String>(variable);
    map['anomalia'] = Variable<String>(anomalia);
    map['valor'] = Variable<double>(valor);
    map['limite'] = Variable<double>(limite);
    map['detectada_en'] = Variable<int>(detectadaEn);
    if (!nullToAbsent || resueltaEn != null) {
      map['resuelta_en'] = Variable<int>(resueltaEn);
    }
    map['leida'] = Variable<int>(leida);
    map['estado_sync'] = Variable<int>(estadoSync);
    return map;
  }

  AlertasCompanion toCompanion(bool nullToAbsent) {
    return AlertasCompanion(
      id: Value(id),
      dispositivoId: Value(dispositivoId),
      variable: Value(variable),
      anomalia: Value(anomalia),
      valor: Value(valor),
      limite: Value(limite),
      detectadaEn: Value(detectadaEn),
      resueltaEn: resueltaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(resueltaEn),
      leida: Value(leida),
      estadoSync: Value(estadoSync),
    );
  }

  factory Alerta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alerta(
      id: serializer.fromJson<int>(json['id']),
      dispositivoId: serializer.fromJson<int>(json['dispositivoId']),
      variable: serializer.fromJson<String>(json['variable']),
      anomalia: serializer.fromJson<String>(json['anomalia']),
      valor: serializer.fromJson<double>(json['valor']),
      limite: serializer.fromJson<double>(json['limite']),
      detectadaEn: serializer.fromJson<int>(json['detectadaEn']),
      resueltaEn: serializer.fromJson<int?>(json['resueltaEn']),
      leida: serializer.fromJson<int>(json['leida']),
      estadoSync: serializer.fromJson<int>(json['estadoSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dispositivoId': serializer.toJson<int>(dispositivoId),
      'variable': serializer.toJson<String>(variable),
      'anomalia': serializer.toJson<String>(anomalia),
      'valor': serializer.toJson<double>(valor),
      'limite': serializer.toJson<double>(limite),
      'detectadaEn': serializer.toJson<int>(detectadaEn),
      'resueltaEn': serializer.toJson<int?>(resueltaEn),
      'leida': serializer.toJson<int>(leida),
      'estadoSync': serializer.toJson<int>(estadoSync),
    };
  }

  Alerta copyWith({
    int? id,
    int? dispositivoId,
    String? variable,
    String? anomalia,
    double? valor,
    double? limite,
    int? detectadaEn,
    Value<int?> resueltaEn = const Value.absent(),
    int? leida,
    int? estadoSync,
  }) => Alerta(
    id: id ?? this.id,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    variable: variable ?? this.variable,
    anomalia: anomalia ?? this.anomalia,
    valor: valor ?? this.valor,
    limite: limite ?? this.limite,
    detectadaEn: detectadaEn ?? this.detectadaEn,
    resueltaEn: resueltaEn.present ? resueltaEn.value : this.resueltaEn,
    leida: leida ?? this.leida,
    estadoSync: estadoSync ?? this.estadoSync,
  );
  Alerta copyWithCompanion(AlertasCompanion data) {
    return Alerta(
      id: data.id.present ? data.id.value : this.id,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      variable: data.variable.present ? data.variable.value : this.variable,
      anomalia: data.anomalia.present ? data.anomalia.value : this.anomalia,
      valor: data.valor.present ? data.valor.value : this.valor,
      limite: data.limite.present ? data.limite.value : this.limite,
      detectadaEn: data.detectadaEn.present
          ? data.detectadaEn.value
          : this.detectadaEn,
      resueltaEn: data.resueltaEn.present
          ? data.resueltaEn.value
          : this.resueltaEn,
      leida: data.leida.present ? data.leida.value : this.leida,
      estadoSync: data.estadoSync.present
          ? data.estadoSync.value
          : this.estadoSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alerta(')
          ..write('id: $id, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('variable: $variable, ')
          ..write('anomalia: $anomalia, ')
          ..write('valor: $valor, ')
          ..write('limite: $limite, ')
          ..write('detectadaEn: $detectadaEn, ')
          ..write('resueltaEn: $resueltaEn, ')
          ..write('leida: $leida, ')
          ..write('estadoSync: $estadoSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dispositivoId,
    variable,
    anomalia,
    valor,
    limite,
    detectadaEn,
    resueltaEn,
    leida,
    estadoSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alerta &&
          other.id == this.id &&
          other.dispositivoId == this.dispositivoId &&
          other.variable == this.variable &&
          other.anomalia == this.anomalia &&
          other.valor == this.valor &&
          other.limite == this.limite &&
          other.detectadaEn == this.detectadaEn &&
          other.resueltaEn == this.resueltaEn &&
          other.leida == this.leida &&
          other.estadoSync == this.estadoSync);
}

class AlertasCompanion extends UpdateCompanion<Alerta> {
  final Value<int> id;
  final Value<int> dispositivoId;
  final Value<String> variable;
  final Value<String> anomalia;
  final Value<double> valor;
  final Value<double> limite;
  final Value<int> detectadaEn;
  final Value<int?> resueltaEn;
  final Value<int> leida;
  final Value<int> estadoSync;
  const AlertasCompanion({
    this.id = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.variable = const Value.absent(),
    this.anomalia = const Value.absent(),
    this.valor = const Value.absent(),
    this.limite = const Value.absent(),
    this.detectadaEn = const Value.absent(),
    this.resueltaEn = const Value.absent(),
    this.leida = const Value.absent(),
    this.estadoSync = const Value.absent(),
  });
  AlertasCompanion.insert({
    this.id = const Value.absent(),
    required int dispositivoId,
    required String variable,
    required String anomalia,
    required double valor,
    required double limite,
    required int detectadaEn,
    this.resueltaEn = const Value.absent(),
    this.leida = const Value.absent(),
    this.estadoSync = const Value.absent(),
  }) : dispositivoId = Value(dispositivoId),
       variable = Value(variable),
       anomalia = Value(anomalia),
       valor = Value(valor),
       limite = Value(limite),
       detectadaEn = Value(detectadaEn);
  static Insertable<Alerta> custom({
    Expression<int>? id,
    Expression<int>? dispositivoId,
    Expression<String>? variable,
    Expression<String>? anomalia,
    Expression<double>? valor,
    Expression<double>? limite,
    Expression<int>? detectadaEn,
    Expression<int>? resueltaEn,
    Expression<int>? leida,
    Expression<int>? estadoSync,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (variable != null) 'variable': variable,
      if (anomalia != null) 'anomalia': anomalia,
      if (valor != null) 'valor': valor,
      if (limite != null) 'limite': limite,
      if (detectadaEn != null) 'detectada_en': detectadaEn,
      if (resueltaEn != null) 'resuelta_en': resueltaEn,
      if (leida != null) 'leida': leida,
      if (estadoSync != null) 'estado_sync': estadoSync,
    });
  }

  AlertasCompanion copyWith({
    Value<int>? id,
    Value<int>? dispositivoId,
    Value<String>? variable,
    Value<String>? anomalia,
    Value<double>? valor,
    Value<double>? limite,
    Value<int>? detectadaEn,
    Value<int?>? resueltaEn,
    Value<int>? leida,
    Value<int>? estadoSync,
  }) {
    return AlertasCompanion(
      id: id ?? this.id,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      variable: variable ?? this.variable,
      anomalia: anomalia ?? this.anomalia,
      valor: valor ?? this.valor,
      limite: limite ?? this.limite,
      detectadaEn: detectadaEn ?? this.detectadaEn,
      resueltaEn: resueltaEn ?? this.resueltaEn,
      leida: leida ?? this.leida,
      estadoSync: estadoSync ?? this.estadoSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<int>(dispositivoId.value);
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (anomalia.present) {
      map['anomalia'] = Variable<String>(anomalia.value);
    }
    if (valor.present) {
      map['valor'] = Variable<double>(valor.value);
    }
    if (limite.present) {
      map['limite'] = Variable<double>(limite.value);
    }
    if (detectadaEn.present) {
      map['detectada_en'] = Variable<int>(detectadaEn.value);
    }
    if (resueltaEn.present) {
      map['resuelta_en'] = Variable<int>(resueltaEn.value);
    }
    if (leida.present) {
      map['leida'] = Variable<int>(leida.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<int>(estadoSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertasCompanion(')
          ..write('id: $id, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('variable: $variable, ')
          ..write('anomalia: $anomalia, ')
          ..write('valor: $valor, ')
          ..write('limite: $limite, ')
          ..write('detectadaEn: $detectadaEn, ')
          ..write('resueltaEn: $resueltaEn, ')
          ..write('leida: $leida, ')
          ..write('estadoSync: $estadoSync')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DispositivosTable dispositivos = $DispositivosTable(this);
  late final $SensoresTable sensores = $SensoresTable(this);
  late final $MedicionesTable mediciones = $MedicionesTable(this);
  late final $AlertasTable alertas = $AlertasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dispositivos,
    sensores,
    mediciones,
    alertas,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dispositivos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sensores', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dispositivos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('mediciones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dispositivos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alertas', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DispositivosTableCreateCompanionBuilder =
    DispositivosCompanion Function({
      Value<int> id,
      Value<String?> nombre,
      required String macAddress,
      Value<int?> loteId,
      Value<String?> loteCodigo,
      Value<String?> loteNombre,
      Value<int?> ultimoSeq,
      required int actualizadoEn,
    });
typedef $$DispositivosTableUpdateCompanionBuilder =
    DispositivosCompanion Function({
      Value<int> id,
      Value<String?> nombre,
      Value<String> macAddress,
      Value<int?> loteId,
      Value<String?> loteCodigo,
      Value<String?> loteNombre,
      Value<int?> ultimoSeq,
      Value<int> actualizadoEn,
    });

final class $$DispositivosTableReferences
    extends BaseReferences<_$AppDatabase, $DispositivosTable, Dispositivo> {
  $$DispositivosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SensoresTable, List<Sensor>> _sensoresRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sensores,
    aliasName: 'dispositivos__id__sensores__dispositivo_id',
  );

  $$SensoresTableProcessedTableManager get sensoresRefs {
    final manager = $$SensoresTableTableManager(
      $_db,
      $_db.sensores,
    ).filter((f) => f.dispositivoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sensoresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicionesTable, List<Medicion>>
  _medicionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediciones,
    aliasName: 'dispositivos__id__mediciones__dispositivo_id',
  );

  $$MedicionesTableProcessedTableManager get medicionesRefs {
    final manager = $$MedicionesTableTableManager(
      $_db,
      $_db.mediciones,
    ).filter((f) => f.dispositivoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertasTable, List<Alerta>> _alertasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alertas,
    aliasName: 'dispositivos__id__alertas__dispositivo_id',
  );

  $$AlertasTableProcessedTableManager get alertasRefs {
    final manager = $$AlertasTableTableManager(
      $_db,
      $_db.alertas,
    ).filter((f) => f.dispositivoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DispositivosTableFilterComposer
    extends Composer<_$AppDatabase, $DispositivosTable> {
  $$DispositivosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get macAddress => $composableBuilder(
    column: $table.macAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loteCodigo => $composableBuilder(
    column: $table.loteCodigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loteNombre => $composableBuilder(
    column: $table.loteNombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ultimoSeq => $composableBuilder(
    column: $table.ultimoSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sensoresRefs(
    Expression<bool> Function($$SensoresTableFilterComposer f) f,
  ) {
    final $$SensoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sensores,
      getReferencedColumn: (t) => t.dispositivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensoresTableFilterComposer(
            $db: $db,
            $table: $db.sensores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicionesRefs(
    Expression<bool> Function($$MedicionesTableFilterComposer f) f,
  ) {
    final $$MedicionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediciones,
      getReferencedColumn: (t) => t.dispositivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicionesTableFilterComposer(
            $db: $db,
            $table: $db.mediciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertasRefs(
    Expression<bool> Function($$AlertasTableFilterComposer f) f,
  ) {
    final $$AlertasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertas,
      getReferencedColumn: (t) => t.dispositivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertasTableFilterComposer(
            $db: $db,
            $table: $db.alertas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DispositivosTableOrderingComposer
    extends Composer<_$AppDatabase, $DispositivosTable> {
  $$DispositivosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get macAddress => $composableBuilder(
    column: $table.macAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loteCodigo => $composableBuilder(
    column: $table.loteCodigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loteNombre => $composableBuilder(
    column: $table.loteNombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ultimoSeq => $composableBuilder(
    column: $table.ultimoSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DispositivosTableAnnotationComposer
    extends Composer<_$AppDatabase, $DispositivosTable> {
  $$DispositivosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get macAddress => $composableBuilder(
    column: $table.macAddress,
    builder: (column) => column,
  );

  GeneratedColumn<int> get loteId =>
      $composableBuilder(column: $table.loteId, builder: (column) => column);

  GeneratedColumn<String> get loteCodigo => $composableBuilder(
    column: $table.loteCodigo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loteNombre => $composableBuilder(
    column: $table.loteNombre,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ultimoSeq =>
      $composableBuilder(column: $table.ultimoSeq, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  Expression<T> sensoresRefs<T extends Object>(
    Expression<T> Function($$SensoresTableAnnotationComposer a) f,
  ) {
    final $$SensoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sensores,
      getReferencedColumn: (t) => t.dispositivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensoresTableAnnotationComposer(
            $db: $db,
            $table: $db.sensores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicionesRefs<T extends Object>(
    Expression<T> Function($$MedicionesTableAnnotationComposer a) f,
  ) {
    final $$MedicionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediciones,
      getReferencedColumn: (t) => t.dispositivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicionesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertasRefs<T extends Object>(
    Expression<T> Function($$AlertasTableAnnotationComposer a) f,
  ) {
    final $$AlertasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertas,
      getReferencedColumn: (t) => t.dispositivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertasTableAnnotationComposer(
            $db: $db,
            $table: $db.alertas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DispositivosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DispositivosTable,
          Dispositivo,
          $$DispositivosTableFilterComposer,
          $$DispositivosTableOrderingComposer,
          $$DispositivosTableAnnotationComposer,
          $$DispositivosTableCreateCompanionBuilder,
          $$DispositivosTableUpdateCompanionBuilder,
          (Dispositivo, $$DispositivosTableReferences),
          Dispositivo,
          PrefetchHooks Function({
            bool sensoresRefs,
            bool medicionesRefs,
            bool alertasRefs,
          })
        > {
  $$DispositivosTableTableManager(_$AppDatabase db, $DispositivosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DispositivosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DispositivosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DispositivosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                Value<String> macAddress = const Value.absent(),
                Value<int?> loteId = const Value.absent(),
                Value<String?> loteCodigo = const Value.absent(),
                Value<String?> loteNombre = const Value.absent(),
                Value<int?> ultimoSeq = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
              }) => DispositivosCompanion(
                id: id,
                nombre: nombre,
                macAddress: macAddress,
                loteId: loteId,
                loteCodigo: loteCodigo,
                loteNombre: loteNombre,
                ultimoSeq: ultimoSeq,
                actualizadoEn: actualizadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                required String macAddress,
                Value<int?> loteId = const Value.absent(),
                Value<String?> loteCodigo = const Value.absent(),
                Value<String?> loteNombre = const Value.absent(),
                Value<int?> ultimoSeq = const Value.absent(),
                required int actualizadoEn,
              }) => DispositivosCompanion.insert(
                id: id,
                nombre: nombre,
                macAddress: macAddress,
                loteId: loteId,
                loteCodigo: loteCodigo,
                loteNombre: loteNombre,
                ultimoSeq: ultimoSeq,
                actualizadoEn: actualizadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DispositivosTable, Dispositivo>(table),
                  $$DispositivosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sensoresRefs = false,
                medicionesRefs = false,
                alertasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sensoresRefs) db.sensores,
                    if (medicionesRefs) db.mediciones,
                    if (alertasRefs) db.alertas,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sensoresRefs)
                        await $_getPrefetchedDataByColumns<
                          Dispositivo,
                          $DispositivosTable,
                          Sensor,
                          $SensoresTable
                        >(
                          currentTable: table,
                          referencedTable: $$DispositivosTableReferences
                              ._sensoresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DispositivosTableReferences(
                                db,
                                table,
                                p0,
                              ).sensoresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dispositivo_id',
                          typedResults: items,
                        ),
                      if (medicionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Dispositivo,
                          $DispositivosTable,
                          Medicion,
                          $MedicionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DispositivosTableReferences
                              ._medicionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DispositivosTableReferences(
                                db,
                                table,
                                p0,
                              ).medicionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dispositivo_id',
                          typedResults: items,
                        ),
                      if (alertasRefs)
                        await $_getPrefetchedDataByColumns<
                          Dispositivo,
                          $DispositivosTable,
                          Alerta,
                          $AlertasTable
                        >(
                          currentTable: table,
                          referencedTable: $$DispositivosTableReferences
                              ._alertasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DispositivosTableReferences(
                                db,
                                table,
                                p0,
                              ).alertasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dispositivo_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DispositivosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DispositivosTable,
      Dispositivo,
      $$DispositivosTableFilterComposer,
      $$DispositivosTableOrderingComposer,
      $$DispositivosTableAnnotationComposer,
      $$DispositivosTableCreateCompanionBuilder,
      $$DispositivosTableUpdateCompanionBuilder,
      (Dispositivo, $$DispositivosTableReferences),
      Dispositivo,
      PrefetchHooks Function({
        bool sensoresRefs,
        bool medicionesRefs,
        bool alertasRefs,
      })
    >;
typedef $$SensoresTableCreateCompanionBuilder = SensoresCompanion Function({
  Value<int> id,
  required int dispositivoId,
  required String tipo,
  Value<String?> unidad,
  Value<double?> umbralMin,
  Value<double?> umbralMax,
  Value<int> umbralesPendientes,
  required int actualizadoEn,
});
typedef $$SensoresTableUpdateCompanionBuilder = SensoresCompanion Function({
  Value<int> id,
  Value<int> dispositivoId,
  Value<String> tipo,
  Value<String?> unidad,
  Value<double?> umbralMin,
  Value<double?> umbralMax,
  Value<int> umbralesPendientes,
  Value<int> actualizadoEn,
});

final class $$SensoresTableReferences
    extends BaseReferences<_$AppDatabase, $SensoresTable, Sensor> {
  $$SensoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DispositivosTable _dispositivoIdTable(_$AppDatabase db) =>
      db.dispositivos.createAlias('sensores__dispositivo_id__dispositivos__id');

  $$DispositivosTableProcessedTableManager get dispositivoId {
    final $_column = $_itemColumn<int>('dispositivo_id')!;

    final manager = $$DispositivosTableTableManager(
      $_db,
      $_db.dispositivos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dispositivoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SensoresTableFilterComposer
    extends Composer<_$AppDatabase, $SensoresTable> {
  $$SensoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get umbralMin => $composableBuilder(
    column: $table.umbralMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get umbralMax => $composableBuilder(
    column: $table.umbralMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get umbralesPendientes => $composableBuilder(
    column: $table.umbralesPendientes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$DispositivosTableFilterComposer get dispositivoId {
    final $$DispositivosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableFilterComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensoresTableOrderingComposer
    extends Composer<_$AppDatabase, $SensoresTable> {
  $$SensoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get umbralMin => $composableBuilder(
    column: $table.umbralMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get umbralMax => $composableBuilder(
    column: $table.umbralMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get umbralesPendientes => $composableBuilder(
    column: $table.umbralesPendientes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$DispositivosTableOrderingComposer get dispositivoId {
    final $$DispositivosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableOrderingComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $SensoresTable> {
  $$SensoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<double> get umbralMin =>
      $composableBuilder(column: $table.umbralMin, builder: (column) => column);

  GeneratedColumn<double> get umbralMax =>
      $composableBuilder(column: $table.umbralMax, builder: (column) => column);

  GeneratedColumn<int> get umbralesPendientes => $composableBuilder(
    column: $table.umbralesPendientes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  $$DispositivosTableAnnotationComposer get dispositivoId {
    final $$DispositivosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableAnnotationComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SensoresTable,
          Sensor,
          $$SensoresTableFilterComposer,
          $$SensoresTableOrderingComposer,
          $$SensoresTableAnnotationComposer,
          $$SensoresTableCreateCompanionBuilder,
          $$SensoresTableUpdateCompanionBuilder,
          (Sensor, $$SensoresTableReferences),
          Sensor,
          PrefetchHooks Function({bool dispositivoId})
        > {
  $$SensoresTableTableManager(_$AppDatabase db, $SensoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SensoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SensoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SensoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dispositivoId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String?> unidad = const Value.absent(),
                Value<double?> umbralMin = const Value.absent(),
                Value<double?> umbralMax = const Value.absent(),
                Value<int> umbralesPendientes = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
              }) => SensoresCompanion(
                id: id,
                dispositivoId: dispositivoId,
                tipo: tipo,
                unidad: unidad,
                umbralMin: umbralMin,
                umbralMax: umbralMax,
                umbralesPendientes: umbralesPendientes,
                actualizadoEn: actualizadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dispositivoId,
                required String tipo,
                Value<String?> unidad = const Value.absent(),
                Value<double?> umbralMin = const Value.absent(),
                Value<double?> umbralMax = const Value.absent(),
                Value<int> umbralesPendientes = const Value.absent(),
                required int actualizadoEn,
              }) => SensoresCompanion.insert(
                id: id,
                dispositivoId: dispositivoId,
                tipo: tipo,
                unidad: unidad,
                umbralMin: umbralMin,
                umbralMax: umbralMax,
                umbralesPendientes: umbralesPendientes,
                actualizadoEn: actualizadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SensoresTable, Sensor>(table),
                  $$SensoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dispositivoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dispositivoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dispositivoId,
                        referencedTable: $$SensoresTableReferences
                            ._dispositivoIdTable(db),
                        referencedColumn: $$SensoresTableReferences
                            ._dispositivoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SensoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SensoresTable,
      Sensor,
      $$SensoresTableFilterComposer,
      $$SensoresTableOrderingComposer,
      $$SensoresTableAnnotationComposer,
      $$SensoresTableCreateCompanionBuilder,
      $$SensoresTableUpdateCompanionBuilder,
      (Sensor, $$SensoresTableReferences),
      Sensor,
      PrefetchHooks Function({bool dispositivoId})
    >;
typedef $$MedicionesTableCreateCompanionBuilder = MedicionesCompanion Function({
  Value<int> id,
  required int dispositivoId,
  Value<double?> temperatura,
  Value<double?> humedadSuelo,
  required int fechaHora,
  Value<int> estadoSync,
  Value<String?> motivoRechazo,
});
typedef $$MedicionesTableUpdateCompanionBuilder = MedicionesCompanion Function({
  Value<int> id,
  Value<int> dispositivoId,
  Value<double?> temperatura,
  Value<double?> humedadSuelo,
  Value<int> fechaHora,
  Value<int> estadoSync,
  Value<String?> motivoRechazo,
});

final class $$MedicionesTableReferences
    extends BaseReferences<_$AppDatabase, $MedicionesTable, Medicion> {
  $$MedicionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DispositivosTable _dispositivoIdTable(_$AppDatabase db) => db
      .dispositivos
      .createAlias('mediciones__dispositivo_id__dispositivos__id');

  $$DispositivosTableProcessedTableManager get dispositivoId {
    final $_column = $_itemColumn<int>('dispositivo_id')!;

    final manager = $$DispositivosTableTableManager(
      $_db,
      $_db.dispositivos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dispositivoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedicionesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicionesTable> {
  $$MedicionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatura => $composableBuilder(
    column: $table.temperatura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get humedadSuelo => $composableBuilder(
    column: $table.humedadSuelo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoRechazo => $composableBuilder(
    column: $table.motivoRechazo,
    builder: (column) => ColumnFilters(column),
  );

  $$DispositivosTableFilterComposer get dispositivoId {
    final $$DispositivosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableFilterComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicionesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicionesTable> {
  $$MedicionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatura => $composableBuilder(
    column: $table.temperatura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get humedadSuelo => $composableBuilder(
    column: $table.humedadSuelo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoRechazo => $composableBuilder(
    column: $table.motivoRechazo,
    builder: (column) => ColumnOrderings(column),
  );

  $$DispositivosTableOrderingComposer get dispositivoId {
    final $$DispositivosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableOrderingComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicionesTable> {
  $$MedicionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get temperatura => $composableBuilder(
    column: $table.temperatura,
    builder: (column) => column,
  );

  GeneratedColumn<double> get humedadSuelo => $composableBuilder(
    column: $table.humedadSuelo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fechaHora =>
      $composableBuilder(column: $table.fechaHora, builder: (column) => column);

  GeneratedColumn<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivoRechazo => $composableBuilder(
    column: $table.motivoRechazo,
    builder: (column) => column,
  );

  $$DispositivosTableAnnotationComposer get dispositivoId {
    final $$DispositivosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableAnnotationComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicionesTable,
          Medicion,
          $$MedicionesTableFilterComposer,
          $$MedicionesTableOrderingComposer,
          $$MedicionesTableAnnotationComposer,
          $$MedicionesTableCreateCompanionBuilder,
          $$MedicionesTableUpdateCompanionBuilder,
          (Medicion, $$MedicionesTableReferences),
          Medicion,
          PrefetchHooks Function({bool dispositivoId})
        > {
  $$MedicionesTableTableManager(_$AppDatabase db, $MedicionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dispositivoId = const Value.absent(),
                Value<double?> temperatura = const Value.absent(),
                Value<double?> humedadSuelo = const Value.absent(),
                Value<int> fechaHora = const Value.absent(),
                Value<int> estadoSync = const Value.absent(),
                Value<String?> motivoRechazo = const Value.absent(),
              }) => MedicionesCompanion(
                id: id,
                dispositivoId: dispositivoId,
                temperatura: temperatura,
                humedadSuelo: humedadSuelo,
                fechaHora: fechaHora,
                estadoSync: estadoSync,
                motivoRechazo: motivoRechazo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dispositivoId,
                Value<double?> temperatura = const Value.absent(),
                Value<double?> humedadSuelo = const Value.absent(),
                required int fechaHora,
                Value<int> estadoSync = const Value.absent(),
                Value<String?> motivoRechazo = const Value.absent(),
              }) => MedicionesCompanion.insert(
                id: id,
                dispositivoId: dispositivoId,
                temperatura: temperatura,
                humedadSuelo: humedadSuelo,
                fechaHora: fechaHora,
                estadoSync: estadoSync,
                motivoRechazo: motivoRechazo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicionesTable, Medicion>(table),
                  $$MedicionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dispositivoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dispositivoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dispositivoId,
                        referencedTable: $$MedicionesTableReferences
                            ._dispositivoIdTable(db),
                        referencedColumn: $$MedicionesTableReferences
                            ._dispositivoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MedicionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicionesTable,
      Medicion,
      $$MedicionesTableFilterComposer,
      $$MedicionesTableOrderingComposer,
      $$MedicionesTableAnnotationComposer,
      $$MedicionesTableCreateCompanionBuilder,
      $$MedicionesTableUpdateCompanionBuilder,
      (Medicion, $$MedicionesTableReferences),
      Medicion,
      PrefetchHooks Function({bool dispositivoId})
    >;
typedef $$AlertasTableCreateCompanionBuilder = AlertasCompanion Function({
  Value<int> id,
  required int dispositivoId,
  required String variable,
  required String anomalia,
  required double valor,
  required double limite,
  required int detectadaEn,
  Value<int?> resueltaEn,
  Value<int> leida,
  Value<int> estadoSync,
});
typedef $$AlertasTableUpdateCompanionBuilder = AlertasCompanion Function({
  Value<int> id,
  Value<int> dispositivoId,
  Value<String> variable,
  Value<String> anomalia,
  Value<double> valor,
  Value<double> limite,
  Value<int> detectadaEn,
  Value<int?> resueltaEn,
  Value<int> leida,
  Value<int> estadoSync,
});

final class $$AlertasTableReferences
    extends BaseReferences<_$AppDatabase, $AlertasTable, Alerta> {
  $$AlertasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DispositivosTable _dispositivoIdTable(_$AppDatabase db) =>
      db.dispositivos.createAlias('alertas__dispositivo_id__dispositivos__id');

  $$DispositivosTableProcessedTableManager get dispositivoId {
    final $_column = $_itemColumn<int>('dispositivo_id')!;

    final manager = $$DispositivosTableTableManager(
      $_db,
      $_db.dispositivos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dispositivoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertasTableFilterComposer
    extends Composer<_$AppDatabase, $AlertasTable> {
  $$AlertasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anomalia => $composableBuilder(
    column: $table.anomalia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get detectadaEn => $composableBuilder(
    column: $table.detectadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resueltaEn => $composableBuilder(
    column: $table.resueltaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leida => $composableBuilder(
    column: $table.leida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnFilters(column),
  );

  $$DispositivosTableFilterComposer get dispositivoId {
    final $$DispositivosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableFilterComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertasTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertasTable> {
  $$AlertasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anomalia => $composableBuilder(
    column: $table.anomalia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get detectadaEn => $composableBuilder(
    column: $table.detectadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resueltaEn => $composableBuilder(
    column: $table.resueltaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leida => $composableBuilder(
    column: $table.leida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnOrderings(column),
  );

  $$DispositivosTableOrderingComposer get dispositivoId {
    final $$DispositivosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableOrderingComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertasTable> {
  $$AlertasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);

  GeneratedColumn<String> get anomalia =>
      $composableBuilder(column: $table.anomalia, builder: (column) => column);

  GeneratedColumn<double> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<double> get limite =>
      $composableBuilder(column: $table.limite, builder: (column) => column);

  GeneratedColumn<int> get detectadaEn => $composableBuilder(
    column: $table.detectadaEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resueltaEn => $composableBuilder(
    column: $table.resueltaEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leida =>
      $composableBuilder(column: $table.leida, builder: (column) => column);

  GeneratedColumn<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => column,
  );

  $$DispositivosTableAnnotationComposer get dispositivoId {
    final $$DispositivosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dispositivoId,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableAnnotationComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertasTable,
          Alerta,
          $$AlertasTableFilterComposer,
          $$AlertasTableOrderingComposer,
          $$AlertasTableAnnotationComposer,
          $$AlertasTableCreateCompanionBuilder,
          $$AlertasTableUpdateCompanionBuilder,
          (Alerta, $$AlertasTableReferences),
          Alerta,
          PrefetchHooks Function({bool dispositivoId})
        > {
  $$AlertasTableTableManager(_$AppDatabase db, $AlertasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dispositivoId = const Value.absent(),
                Value<String> variable = const Value.absent(),
                Value<String> anomalia = const Value.absent(),
                Value<double> valor = const Value.absent(),
                Value<double> limite = const Value.absent(),
                Value<int> detectadaEn = const Value.absent(),
                Value<int?> resueltaEn = const Value.absent(),
                Value<int> leida = const Value.absent(),
                Value<int> estadoSync = const Value.absent(),
              }) => AlertasCompanion(
                id: id,
                dispositivoId: dispositivoId,
                variable: variable,
                anomalia: anomalia,
                valor: valor,
                limite: limite,
                detectadaEn: detectadaEn,
                resueltaEn: resueltaEn,
                leida: leida,
                estadoSync: estadoSync,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dispositivoId,
                required String variable,
                required String anomalia,
                required double valor,
                required double limite,
                required int detectadaEn,
                Value<int?> resueltaEn = const Value.absent(),
                Value<int> leida = const Value.absent(),
                Value<int> estadoSync = const Value.absent(),
              }) => AlertasCompanion.insert(
                id: id,
                dispositivoId: dispositivoId,
                variable: variable,
                anomalia: anomalia,
                valor: valor,
                limite: limite,
                detectadaEn: detectadaEn,
                resueltaEn: resueltaEn,
                leida: leida,
                estadoSync: estadoSync,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertasTable, Alerta>(table),
                  $$AlertasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dispositivoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dispositivoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dispositivoId,
                        referencedTable: $$AlertasTableReferences
                            ._dispositivoIdTable(db),
                        referencedColumn: $$AlertasTableReferences
                            ._dispositivoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AlertasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertasTable,
      Alerta,
      $$AlertasTableFilterComposer,
      $$AlertasTableOrderingComposer,
      $$AlertasTableAnnotationComposer,
      $$AlertasTableCreateCompanionBuilder,
      $$AlertasTableUpdateCompanionBuilder,
      (Alerta, $$AlertasTableReferences),
      Alerta,
      PrefetchHooks Function({bool dispositivoId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DispositivosTableTableManager get dispositivos =>
      $$DispositivosTableTableManager(_db, _db.dispositivos);
  $$SensoresTableTableManager get sensores =>
      $$SensoresTableTableManager(_db, _db.sensores);
  $$MedicionesTableTableManager get mediciones =>
      $$MedicionesTableTableManager(_db, _db.mediciones);
  $$AlertasTableTableManager get alertas =>
      $$AlertasTableTableManager(_db, _db.alertas);
}
