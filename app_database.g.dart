// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DriversTable extends Drivers with TableInfo<$DriversTable, Driver> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DriversTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    photoPath,
    photoUrl,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drivers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Driver> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Driver map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Driver(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DriversTable createAlias(String alias) {
    return $DriversTable(attachedDatabase, alias);
  }
}

class Driver extends DataClass implements Insertable<Driver> {
  final int id;
  final String name;
  final String? photoPath;
  final String? photoUrl;
  final bool isActive;
  final DateTime createdAt;
  const Driver({
    required this.id,
    required this.name,
    this.photoPath,
    this.photoUrl,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DriversCompanion toCompanion(bool nullToAbsent) {
    return DriversCompanion(
      id: Value(id),
      name: Value(name),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory Driver.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Driver(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Driver copyWith({
    int? id,
    String? name,
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoUrl = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
  }) => Driver(
    id: id ?? this.id,
    name: name ?? this.name,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  Driver copyWithCompanion(DriversCompanion data) {
    return Driver(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Driver(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, photoPath, photoUrl, isActive, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Driver &&
          other.id == this.id &&
          other.name == this.name &&
          other.photoPath == this.photoPath &&
          other.photoUrl == this.photoUrl &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class DriversCompanion extends UpdateCompanion<Driver> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> photoPath;
  final Value<String?> photoUrl;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  const DriversCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DriversCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.photoPath = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Driver> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? photoPath,
    Expression<String>? photoUrl,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DriversCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? photoPath,
    Value<String?>? photoUrl,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
  }) {
    return DriversCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPath: photoPath ?? this.photoPath,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DriversCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RacesTable extends Races with TableInfo<$RacesTable, Race> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RacesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KGV'),
  );
  static const VerificationMeta _raceDateMeta = const VerificationMeta(
    'raceDate',
  );
  @override
  late final GeneratedColumn<String> raceDate = GeneratedColumn<String>(
    'race_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackCodeMeta = const VerificationMeta(
    'trackCode',
  );
  @override
  late final GeneratedColumn<String> trackCode = GeneratedColumn<String>(
    'track_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kgv_113'),
  );
  static const VerificationMeta _trackLengthMetersMeta = const VerificationMeta(
    'trackLengthMeters',
  );
  @override
  late final GeneratedColumn<int> trackLengthMeters = GeneratedColumn<int>(
    'track_length_meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _configurationNoteMeta = const VerificationMeta(
    'configurationNote',
  );
  @override
  late final GeneratedColumn<String> configurationNote =
      GeneratedColumn<String>(
        'configuration_note',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    venue,
    raceDate,
    trackCode,
    trackLengthMeters,
    configurationNote,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'races';
  @override
  VerificationContext validateIntegrity(
    Insertable<Race> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    if (data.containsKey('race_date')) {
      context.handle(
        _raceDateMeta,
        raceDate.isAcceptableOrUnknown(data['race_date']!, _raceDateMeta),
      );
    }
    if (data.containsKey('track_code')) {
      context.handle(
        _trackCodeMeta,
        trackCode.isAcceptableOrUnknown(data['track_code']!, _trackCodeMeta),
      );
    }
    if (data.containsKey('track_length_meters')) {
      context.handle(
        _trackLengthMetersMeta,
        trackLengthMeters.isAcceptableOrUnknown(
          data['track_length_meters']!,
          _trackLengthMetersMeta,
        ),
      );
    }
    if (data.containsKey('configuration_note')) {
      context.handle(
        _configurationNoteMeta,
        configurationNote.isAcceptableOrUnknown(
          data['configuration_note']!,
          _configurationNoteMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Race map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Race(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      )!,
      raceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}race_date'],
      ),
      trackCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_code'],
      )!,
      trackLengthMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_length_meters'],
      ),
      configurationNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}configuration_note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RacesTable createAlias(String alias) {
    return $RacesTable(attachedDatabase, alias);
  }
}

class Race extends DataClass implements Insertable<Race> {
  final int id;
  final String name;
  final String venue;
  final String? raceDate;
  final String trackCode;
  final int? trackLengthMeters;
  final String? configurationNote;
  final DateTime createdAt;
  const Race({
    required this.id,
    required this.name,
    required this.venue,
    this.raceDate,
    required this.trackCode,
    this.trackLengthMeters,
    this.configurationNote,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['venue'] = Variable<String>(venue);
    if (!nullToAbsent || raceDate != null) {
      map['race_date'] = Variable<String>(raceDate);
    }
    map['track_code'] = Variable<String>(trackCode);
    if (!nullToAbsent || trackLengthMeters != null) {
      map['track_length_meters'] = Variable<int>(trackLengthMeters);
    }
    if (!nullToAbsent || configurationNote != null) {
      map['configuration_note'] = Variable<String>(configurationNote);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RacesCompanion toCompanion(bool nullToAbsent) {
    return RacesCompanion(
      id: Value(id),
      name: Value(name),
      venue: Value(venue),
      raceDate: raceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(raceDate),
      trackCode: Value(trackCode),
      trackLengthMeters: trackLengthMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(trackLengthMeters),
      configurationNote: configurationNote == null && nullToAbsent
          ? const Value.absent()
          : Value(configurationNote),
      createdAt: Value(createdAt),
    );
  }

  factory Race.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Race(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      venue: serializer.fromJson<String>(json['venue']),
      raceDate: serializer.fromJson<String?>(json['raceDate']),
      trackCode: serializer.fromJson<String>(json['trackCode']),
      trackLengthMeters: serializer.fromJson<int?>(json['trackLengthMeters']),
      configurationNote: serializer.fromJson<String?>(
        json['configurationNote'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'venue': serializer.toJson<String>(venue),
      'raceDate': serializer.toJson<String?>(raceDate),
      'trackCode': serializer.toJson<String>(trackCode),
      'trackLengthMeters': serializer.toJson<int?>(trackLengthMeters),
      'configurationNote': serializer.toJson<String?>(configurationNote),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Race copyWith({
    int? id,
    String? name,
    String? venue,
    Value<String?> raceDate = const Value.absent(),
    String? trackCode,
    Value<int?> trackLengthMeters = const Value.absent(),
    Value<String?> configurationNote = const Value.absent(),
    DateTime? createdAt,
  }) => Race(
    id: id ?? this.id,
    name: name ?? this.name,
    venue: venue ?? this.venue,
    raceDate: raceDate.present ? raceDate.value : this.raceDate,
    trackCode: trackCode ?? this.trackCode,
    trackLengthMeters: trackLengthMeters.present
        ? trackLengthMeters.value
        : this.trackLengthMeters,
    configurationNote: configurationNote.present
        ? configurationNote.value
        : this.configurationNote,
    createdAt: createdAt ?? this.createdAt,
  );
  Race copyWithCompanion(RacesCompanion data) {
    return Race(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      venue: data.venue.present ? data.venue.value : this.venue,
      raceDate: data.raceDate.present ? data.raceDate.value : this.raceDate,
      trackCode: data.trackCode.present ? data.trackCode.value : this.trackCode,
      trackLengthMeters: data.trackLengthMeters.present
          ? data.trackLengthMeters.value
          : this.trackLengthMeters,
      configurationNote: data.configurationNote.present
          ? data.configurationNote.value
          : this.configurationNote,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Race(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('venue: $venue, ')
          ..write('raceDate: $raceDate, ')
          ..write('trackCode: $trackCode, ')
          ..write('trackLengthMeters: $trackLengthMeters, ')
          ..write('configurationNote: $configurationNote, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    venue,
    raceDate,
    trackCode,
    trackLengthMeters,
    configurationNote,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Race &&
          other.id == this.id &&
          other.name == this.name &&
          other.venue == this.venue &&
          other.raceDate == this.raceDate &&
          other.trackCode == this.trackCode &&
          other.trackLengthMeters == this.trackLengthMeters &&
          other.configurationNote == this.configurationNote &&
          other.createdAt == this.createdAt);
}

class RacesCompanion extends UpdateCompanion<Race> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> venue;
  final Value<String?> raceDate;
  final Value<String> trackCode;
  final Value<int?> trackLengthMeters;
  final Value<String?> configurationNote;
  final Value<DateTime> createdAt;
  const RacesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.venue = const Value.absent(),
    this.raceDate = const Value.absent(),
    this.trackCode = const Value.absent(),
    this.trackLengthMeters = const Value.absent(),
    this.configurationNote = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RacesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.venue = const Value.absent(),
    this.raceDate = const Value.absent(),
    this.trackCode = const Value.absent(),
    this.trackLengthMeters = const Value.absent(),
    this.configurationNote = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Race> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? venue,
    Expression<String>? raceDate,
    Expression<String>? trackCode,
    Expression<int>? trackLengthMeters,
    Expression<String>? configurationNote,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (venue != null) 'venue': venue,
      if (raceDate != null) 'race_date': raceDate,
      if (trackCode != null) 'track_code': trackCode,
      if (trackLengthMeters != null) 'track_length_meters': trackLengthMeters,
      if (configurationNote != null) 'configuration_note': configurationNote,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RacesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? venue,
    Value<String?>? raceDate,
    Value<String>? trackCode,
    Value<int?>? trackLengthMeters,
    Value<String?>? configurationNote,
    Value<DateTime>? createdAt,
  }) {
    return RacesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      venue: venue ?? this.venue,
      raceDate: raceDate ?? this.raceDate,
      trackCode: trackCode ?? this.trackCode,
      trackLengthMeters: trackLengthMeters ?? this.trackLengthMeters,
      configurationNote: configurationNote ?? this.configurationNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (raceDate.present) {
      map['race_date'] = Variable<String>(raceDate.value);
    }
    if (trackCode.present) {
      map['track_code'] = Variable<String>(trackCode.value);
    }
    if (trackLengthMeters.present) {
      map['track_length_meters'] = Variable<int>(trackLengthMeters.value);
    }
    if (configurationNote.present) {
      map['configuration_note'] = Variable<String>(configurationNote.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RacesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('venue: $venue, ')
          ..write('raceDate: $raceDate, ')
          ..write('trackCode: $trackCode, ')
          ..write('trackLengthMeters: $trackLengthMeters, ')
          ..write('configurationNote: $configurationNote, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RaceResultsTable extends RaceResults
    with TableInfo<$RaceResultsTable, RaceResult> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RaceResultsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _raceIdMeta = const VerificationMeta('raceId');
  @override
  late final GeneratedColumn<int> raceId = GeneratedColumn<int>(
    'race_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES races (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _driverIdMeta = const VerificationMeta(
    'driverId',
  );
  @override
  late final GeneratedColumn<int> driverId = GeneratedColumn<int>(
    'driver_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drivers (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bestLapMeta = const VerificationMeta(
    'bestLap',
  );
  @override
  late final GeneratedColumn<String> bestLap = GeneratedColumn<String>(
    'best_lap',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestLapMsMeta = const VerificationMeta(
    'bestLapMs',
  );
  @override
  late final GeneratedColumn<int> bestLapMs = GeneratedColumn<int>(
    'best_lap_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceFileMeta = const VerificationMeta(
    'sourceFile',
  );
  @override
  late final GeneratedColumn<String> sourceFile = GeneratedColumn<String>(
    'source_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importBatchIdMeta = const VerificationMeta(
    'importBatchId',
  );
  @override
  late final GeneratedColumn<String> importBatchId = GeneratedColumn<String>(
    'import_batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    raceId,
    driverId,
    position,
    points,
    bestLap,
    bestLapMs,
    sourceFile,
    importBatchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'race_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<RaceResult> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('race_id')) {
      context.handle(
        _raceIdMeta,
        raceId.isAcceptableOrUnknown(data['race_id']!, _raceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_raceIdMeta);
    }
    if (data.containsKey('driver_id')) {
      context.handle(
        _driverIdMeta,
        driverId.isAcceptableOrUnknown(data['driver_id']!, _driverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_driverIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    }
    if (data.containsKey('best_lap')) {
      context.handle(
        _bestLapMeta,
        bestLap.isAcceptableOrUnknown(data['best_lap']!, _bestLapMeta),
      );
    }
    if (data.containsKey('best_lap_ms')) {
      context.handle(
        _bestLapMsMeta,
        bestLapMs.isAcceptableOrUnknown(data['best_lap_ms']!, _bestLapMsMeta),
      );
    }
    if (data.containsKey('source_file')) {
      context.handle(
        _sourceFileMeta,
        sourceFile.isAcceptableOrUnknown(data['source_file']!, _sourceFileMeta),
      );
    }
    if (data.containsKey('import_batch_id')) {
      context.handle(
        _importBatchIdMeta,
        importBatchId.isAcceptableOrUnknown(
          data['import_batch_id']!,
          _importBatchIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RaceResult map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RaceResult(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      raceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}race_id'],
      )!,
      driverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}driver_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points'],
      )!,
      bestLap: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}best_lap'],
      ),
      bestLapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_lap_ms'],
      ),
      sourceFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_file'],
      ),
      importBatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}import_batch_id'],
      ),
    );
  }

  @override
  $RaceResultsTable createAlias(String alias) {
    return $RaceResultsTable(attachedDatabase, alias);
  }
}

class RaceResult extends DataClass implements Insertable<RaceResult> {
  final int id;
  final int raceId;
  final int driverId;
  final int position;
  final double points;
  final String? bestLap;
  final int? bestLapMs;
  final String? sourceFile;
  final String? importBatchId;
  const RaceResult({
    required this.id,
    required this.raceId,
    required this.driverId,
    required this.position,
    required this.points,
    this.bestLap,
    this.bestLapMs,
    this.sourceFile,
    this.importBatchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['race_id'] = Variable<int>(raceId);
    map['driver_id'] = Variable<int>(driverId);
    map['position'] = Variable<int>(position);
    map['points'] = Variable<double>(points);
    if (!nullToAbsent || bestLap != null) {
      map['best_lap'] = Variable<String>(bestLap);
    }
    if (!nullToAbsent || bestLapMs != null) {
      map['best_lap_ms'] = Variable<int>(bestLapMs);
    }
    if (!nullToAbsent || sourceFile != null) {
      map['source_file'] = Variable<String>(sourceFile);
    }
    if (!nullToAbsent || importBatchId != null) {
      map['import_batch_id'] = Variable<String>(importBatchId);
    }
    return map;
  }

  RaceResultsCompanion toCompanion(bool nullToAbsent) {
    return RaceResultsCompanion(
      id: Value(id),
      raceId: Value(raceId),
      driverId: Value(driverId),
      position: Value(position),
      points: Value(points),
      bestLap: bestLap == null && nullToAbsent
          ? const Value.absent()
          : Value(bestLap),
      bestLapMs: bestLapMs == null && nullToAbsent
          ? const Value.absent()
          : Value(bestLapMs),
      sourceFile: sourceFile == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceFile),
      importBatchId: importBatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(importBatchId),
    );
  }

  factory RaceResult.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RaceResult(
      id: serializer.fromJson<int>(json['id']),
      raceId: serializer.fromJson<int>(json['raceId']),
      driverId: serializer.fromJson<int>(json['driverId']),
      position: serializer.fromJson<int>(json['position']),
      points: serializer.fromJson<double>(json['points']),
      bestLap: serializer.fromJson<String?>(json['bestLap']),
      bestLapMs: serializer.fromJson<int?>(json['bestLapMs']),
      sourceFile: serializer.fromJson<String?>(json['sourceFile']),
      importBatchId: serializer.fromJson<String?>(json['importBatchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'raceId': serializer.toJson<int>(raceId),
      'driverId': serializer.toJson<int>(driverId),
      'position': serializer.toJson<int>(position),
      'points': serializer.toJson<double>(points),
      'bestLap': serializer.toJson<String?>(bestLap),
      'bestLapMs': serializer.toJson<int?>(bestLapMs),
      'sourceFile': serializer.toJson<String?>(sourceFile),
      'importBatchId': serializer.toJson<String?>(importBatchId),
    };
  }

  RaceResult copyWith({
    int? id,
    int? raceId,
    int? driverId,
    int? position,
    double? points,
    Value<String?> bestLap = const Value.absent(),
    Value<int?> bestLapMs = const Value.absent(),
    Value<String?> sourceFile = const Value.absent(),
    Value<String?> importBatchId = const Value.absent(),
  }) => RaceResult(
    id: id ?? this.id,
    raceId: raceId ?? this.raceId,
    driverId: driverId ?? this.driverId,
    position: position ?? this.position,
    points: points ?? this.points,
    bestLap: bestLap.present ? bestLap.value : this.bestLap,
    bestLapMs: bestLapMs.present ? bestLapMs.value : this.bestLapMs,
    sourceFile: sourceFile.present ? sourceFile.value : this.sourceFile,
    importBatchId: importBatchId.present
        ? importBatchId.value
        : this.importBatchId,
  );
  RaceResult copyWithCompanion(RaceResultsCompanion data) {
    return RaceResult(
      id: data.id.present ? data.id.value : this.id,
      raceId: data.raceId.present ? data.raceId.value : this.raceId,
      driverId: data.driverId.present ? data.driverId.value : this.driverId,
      position: data.position.present ? data.position.value : this.position,
      points: data.points.present ? data.points.value : this.points,
      bestLap: data.bestLap.present ? data.bestLap.value : this.bestLap,
      bestLapMs: data.bestLapMs.present ? data.bestLapMs.value : this.bestLapMs,
      sourceFile: data.sourceFile.present
          ? data.sourceFile.value
          : this.sourceFile,
      importBatchId: data.importBatchId.present
          ? data.importBatchId.value
          : this.importBatchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RaceResult(')
          ..write('id: $id, ')
          ..write('raceId: $raceId, ')
          ..write('driverId: $driverId, ')
          ..write('position: $position, ')
          ..write('points: $points, ')
          ..write('bestLap: $bestLap, ')
          ..write('bestLapMs: $bestLapMs, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('importBatchId: $importBatchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    raceId,
    driverId,
    position,
    points,
    bestLap,
    bestLapMs,
    sourceFile,
    importBatchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RaceResult &&
          other.id == this.id &&
          other.raceId == this.raceId &&
          other.driverId == this.driverId &&
          other.position == this.position &&
          other.points == this.points &&
          other.bestLap == this.bestLap &&
          other.bestLapMs == this.bestLapMs &&
          other.sourceFile == this.sourceFile &&
          other.importBatchId == this.importBatchId);
}

class RaceResultsCompanion extends UpdateCompanion<RaceResult> {
  final Value<int> id;
  final Value<int> raceId;
  final Value<int> driverId;
  final Value<int> position;
  final Value<double> points;
  final Value<String?> bestLap;
  final Value<int?> bestLapMs;
  final Value<String?> sourceFile;
  final Value<String?> importBatchId;
  const RaceResultsCompanion({
    this.id = const Value.absent(),
    this.raceId = const Value.absent(),
    this.driverId = const Value.absent(),
    this.position = const Value.absent(),
    this.points = const Value.absent(),
    this.bestLap = const Value.absent(),
    this.bestLapMs = const Value.absent(),
    this.sourceFile = const Value.absent(),
    this.importBatchId = const Value.absent(),
  });
  RaceResultsCompanion.insert({
    this.id = const Value.absent(),
    required int raceId,
    required int driverId,
    required int position,
    this.points = const Value.absent(),
    this.bestLap = const Value.absent(),
    this.bestLapMs = const Value.absent(),
    this.sourceFile = const Value.absent(),
    this.importBatchId = const Value.absent(),
  }) : raceId = Value(raceId),
       driverId = Value(driverId),
       position = Value(position);
  static Insertable<RaceResult> custom({
    Expression<int>? id,
    Expression<int>? raceId,
    Expression<int>? driverId,
    Expression<int>? position,
    Expression<double>? points,
    Expression<String>? bestLap,
    Expression<int>? bestLapMs,
    Expression<String>? sourceFile,
    Expression<String>? importBatchId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (raceId != null) 'race_id': raceId,
      if (driverId != null) 'driver_id': driverId,
      if (position != null) 'position': position,
      if (points != null) 'points': points,
      if (bestLap != null) 'best_lap': bestLap,
      if (bestLapMs != null) 'best_lap_ms': bestLapMs,
      if (sourceFile != null) 'source_file': sourceFile,
      if (importBatchId != null) 'import_batch_id': importBatchId,
    });
  }

  RaceResultsCompanion copyWith({
    Value<int>? id,
    Value<int>? raceId,
    Value<int>? driverId,
    Value<int>? position,
    Value<double>? points,
    Value<String?>? bestLap,
    Value<int?>? bestLapMs,
    Value<String?>? sourceFile,
    Value<String?>? importBatchId,
  }) {
    return RaceResultsCompanion(
      id: id ?? this.id,
      raceId: raceId ?? this.raceId,
      driverId: driverId ?? this.driverId,
      position: position ?? this.position,
      points: points ?? this.points,
      bestLap: bestLap ?? this.bestLap,
      bestLapMs: bestLapMs ?? this.bestLapMs,
      sourceFile: sourceFile ?? this.sourceFile,
      importBatchId: importBatchId ?? this.importBatchId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (raceId.present) {
      map['race_id'] = Variable<int>(raceId.value);
    }
    if (driverId.present) {
      map['driver_id'] = Variable<int>(driverId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (bestLap.present) {
      map['best_lap'] = Variable<String>(bestLap.value);
    }
    if (bestLapMs.present) {
      map['best_lap_ms'] = Variable<int>(bestLapMs.value);
    }
    if (sourceFile.present) {
      map['source_file'] = Variable<String>(sourceFile.value);
    }
    if (importBatchId.present) {
      map['import_batch_id'] = Variable<String>(importBatchId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RaceResultsCompanion(')
          ..write('id: $id, ')
          ..write('raceId: $raceId, ')
          ..write('driverId: $driverId, ')
          ..write('position: $position, ')
          ..write('points: $points, ')
          ..write('bestLap: $bestLap, ')
          ..write('bestLapMs: $bestLapMs, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('importBatchId: $importBatchId')
          ..write(')'))
        .toString();
  }
}

class $ImportBatchesTable extends ImportBatches
    with TableInfo<$ImportBatchesTable, ImportBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _raceIdMeta = const VerificationMeta('raceId');
  @override
  late final GeneratedColumn<int> raceId = GeneratedColumn<int>(
    'race_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES races (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceFileMeta = const VerificationMeta(
    'sourceFile',
  );
  @override
  late final GeneratedColumn<String> sourceFile = GeneratedColumn<String>(
    'source_file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _insertedRowsMeta = const VerificationMeta(
    'insertedRows',
  );
  @override
  late final GeneratedColumn<int> insertedRows = GeneratedColumn<int>(
    'inserted_rows',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdRaceMeta = const VerificationMeta(
    'createdRace',
  );
  @override
  late final GeneratedColumn<bool> createdRace = GeneratedColumn<bool>(
    'created_race',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("created_race" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    raceId,
    sourceFile,
    importedAt,
    insertedRows,
    createdRace,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('race_id')) {
      context.handle(
        _raceIdMeta,
        raceId.isAcceptableOrUnknown(data['race_id']!, _raceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_raceIdMeta);
    }
    if (data.containsKey('source_file')) {
      context.handle(
        _sourceFileMeta,
        sourceFile.isAcceptableOrUnknown(data['source_file']!, _sourceFileMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceFileMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    }
    if (data.containsKey('inserted_rows')) {
      context.handle(
        _insertedRowsMeta,
        insertedRows.isAcceptableOrUnknown(
          data['inserted_rows']!,
          _insertedRowsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_insertedRowsMeta);
    }
    if (data.containsKey('created_race')) {
      context.handle(
        _createdRaceMeta,
        createdRace.isAcceptableOrUnknown(
          data['created_race']!,
          _createdRaceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      raceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}race_id'],
      )!,
      sourceFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_file'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
      insertedRows: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inserted_rows'],
      )!,
      createdRace: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}created_race'],
      )!,
    );
  }

  @override
  $ImportBatchesTable createAlias(String alias) {
    return $ImportBatchesTable(attachedDatabase, alias);
  }
}

class ImportBatch extends DataClass implements Insertable<ImportBatch> {
  final String id;
  final int raceId;
  final String sourceFile;
  final DateTime importedAt;
  final int insertedRows;
  final bool createdRace;
  const ImportBatch({
    required this.id,
    required this.raceId,
    required this.sourceFile,
    required this.importedAt,
    required this.insertedRows,
    required this.createdRace,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['race_id'] = Variable<int>(raceId);
    map['source_file'] = Variable<String>(sourceFile);
    map['imported_at'] = Variable<DateTime>(importedAt);
    map['inserted_rows'] = Variable<int>(insertedRows);
    map['created_race'] = Variable<bool>(createdRace);
    return map;
  }

  ImportBatchesCompanion toCompanion(bool nullToAbsent) {
    return ImportBatchesCompanion(
      id: Value(id),
      raceId: Value(raceId),
      sourceFile: Value(sourceFile),
      importedAt: Value(importedAt),
      insertedRows: Value(insertedRows),
      createdRace: Value(createdRace),
    );
  }

  factory ImportBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBatch(
      id: serializer.fromJson<String>(json['id']),
      raceId: serializer.fromJson<int>(json['raceId']),
      sourceFile: serializer.fromJson<String>(json['sourceFile']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      insertedRows: serializer.fromJson<int>(json['insertedRows']),
      createdRace: serializer.fromJson<bool>(json['createdRace']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'raceId': serializer.toJson<int>(raceId),
      'sourceFile': serializer.toJson<String>(sourceFile),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'insertedRows': serializer.toJson<int>(insertedRows),
      'createdRace': serializer.toJson<bool>(createdRace),
    };
  }

  ImportBatch copyWith({
    String? id,
    int? raceId,
    String? sourceFile,
    DateTime? importedAt,
    int? insertedRows,
    bool? createdRace,
  }) => ImportBatch(
    id: id ?? this.id,
    raceId: raceId ?? this.raceId,
    sourceFile: sourceFile ?? this.sourceFile,
    importedAt: importedAt ?? this.importedAt,
    insertedRows: insertedRows ?? this.insertedRows,
    createdRace: createdRace ?? this.createdRace,
  );
  ImportBatch copyWithCompanion(ImportBatchesCompanion data) {
    return ImportBatch(
      id: data.id.present ? data.id.value : this.id,
      raceId: data.raceId.present ? data.raceId.value : this.raceId,
      sourceFile: data.sourceFile.present
          ? data.sourceFile.value
          : this.sourceFile,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      insertedRows: data.insertedRows.present
          ? data.insertedRows.value
          : this.insertedRows,
      createdRace: data.createdRace.present
          ? data.createdRace.value
          : this.createdRace,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatch(')
          ..write('id: $id, ')
          ..write('raceId: $raceId, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('importedAt: $importedAt, ')
          ..write('insertedRows: $insertedRows, ')
          ..write('createdRace: $createdRace')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    raceId,
    sourceFile,
    importedAt,
    insertedRows,
    createdRace,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBatch &&
          other.id == this.id &&
          other.raceId == this.raceId &&
          other.sourceFile == this.sourceFile &&
          other.importedAt == this.importedAt &&
          other.insertedRows == this.insertedRows &&
          other.createdRace == this.createdRace);
}

class ImportBatchesCompanion extends UpdateCompanion<ImportBatch> {
  final Value<String> id;
  final Value<int> raceId;
  final Value<String> sourceFile;
  final Value<DateTime> importedAt;
  final Value<int> insertedRows;
  final Value<bool> createdRace;
  final Value<int> rowid;
  const ImportBatchesCompanion({
    this.id = const Value.absent(),
    this.raceId = const Value.absent(),
    this.sourceFile = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.insertedRows = const Value.absent(),
    this.createdRace = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportBatchesCompanion.insert({
    required String id,
    required int raceId,
    required String sourceFile,
    this.importedAt = const Value.absent(),
    required int insertedRows,
    this.createdRace = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       raceId = Value(raceId),
       sourceFile = Value(sourceFile),
       insertedRows = Value(insertedRows);
  static Insertable<ImportBatch> custom({
    Expression<String>? id,
    Expression<int>? raceId,
    Expression<String>? sourceFile,
    Expression<DateTime>? importedAt,
    Expression<int>? insertedRows,
    Expression<bool>? createdRace,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (raceId != null) 'race_id': raceId,
      if (sourceFile != null) 'source_file': sourceFile,
      if (importedAt != null) 'imported_at': importedAt,
      if (insertedRows != null) 'inserted_rows': insertedRows,
      if (createdRace != null) 'created_race': createdRace,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportBatchesCompanion copyWith({
    Value<String>? id,
    Value<int>? raceId,
    Value<String>? sourceFile,
    Value<DateTime>? importedAt,
    Value<int>? insertedRows,
    Value<bool>? createdRace,
    Value<int>? rowid,
  }) {
    return ImportBatchesCompanion(
      id: id ?? this.id,
      raceId: raceId ?? this.raceId,
      sourceFile: sourceFile ?? this.sourceFile,
      importedAt: importedAt ?? this.importedAt,
      insertedRows: insertedRows ?? this.insertedRows,
      createdRace: createdRace ?? this.createdRace,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (raceId.present) {
      map['race_id'] = Variable<int>(raceId.value);
    }
    if (sourceFile.present) {
      map['source_file'] = Variable<String>(sourceFile.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (insertedRows.present) {
      map['inserted_rows'] = Variable<int>(insertedRows.value);
    }
    if (createdRace.present) {
      map['created_race'] = Variable<bool>(createdRace.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchesCompanion(')
          ..write('id: $id, ')
          ..write('raceId: $raceId, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('importedAt: $importedAt, ')
          ..write('insertedRows: $insertedRows, ')
          ..write('createdRace: $createdRace, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DriversTable drivers = $DriversTable(this);
  late final $RacesTable races = $RacesTable(this);
  late final $RaceResultsTable raceResults = $RaceResultsTable(this);
  late final $ImportBatchesTable importBatches = $ImportBatchesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    drivers,
    races,
    raceResults,
    importBatches,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'races',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('race_results', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'races',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('import_batches', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DriversTableCreateCompanionBuilder = DriversCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> photoPath,
  Value<String?> photoUrl,
  Value<bool> isActive,
  Value<DateTime> createdAt,
});
typedef $$DriversTableUpdateCompanionBuilder = DriversCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> photoPath,
  Value<String?> photoUrl,
  Value<bool> isActive,
  Value<DateTime> createdAt,
});

final class $$DriversTableReferences
    extends BaseReferences<_$AppDatabase, $DriversTable, Driver> {
  $$DriversTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RaceResultsTable, List<RaceResult>>
  _raceResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.raceResults,
    aliasName: 'drivers__id__race_results__driver_id',
  );

  $$RaceResultsTableProcessedTableManager get raceResultsRefs {
    final manager = $$RaceResultsTableTableManager(
      $_db,
      $_db.raceResults,
    ).filter((f) => f.driverId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_raceResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DriversTableFilterComposer
    extends Composer<_$AppDatabase, $DriversTable> {
  $$DriversTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> raceResultsRefs(
    Expression<bool> Function($$RaceResultsTableFilterComposer f) f,
  ) {
    final $$RaceResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.raceResults,
      getReferencedColumn: (t) => t.driverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RaceResultsTableFilterComposer(
            $db: $db,
            $table: $db.raceResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DriversTableOrderingComposer
    extends Composer<_$AppDatabase, $DriversTable> {
  $$DriversTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DriversTableAnnotationComposer
    extends Composer<_$AppDatabase, $DriversTable> {
  $$DriversTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> raceResultsRefs<T extends Object>(
    Expression<T> Function($$RaceResultsTableAnnotationComposer a) f,
  ) {
    final $$RaceResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.raceResults,
      getReferencedColumn: (t) => t.driverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RaceResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.raceResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DriversTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DriversTable,
          Driver,
          $$DriversTableFilterComposer,
          $$DriversTableOrderingComposer,
          $$DriversTableAnnotationComposer,
          $$DriversTableCreateCompanionBuilder,
          $$DriversTableUpdateCompanionBuilder,
          (Driver, $$DriversTableReferences),
          Driver,
          PrefetchHooks Function({bool raceResultsRefs})
        > {
  $$DriversTableTableManager(_$AppDatabase db, $DriversTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DriversTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DriversTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DriversTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DriversCompanion(
                id: id,
                name: name,
                photoPath: photoPath,
                photoUrl: photoUrl,
                isActive: isActive,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DriversCompanion.insert(
                id: id,
                name: name,
                photoPath: photoPath,
                photoUrl: photoUrl,
                isActive: isActive,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DriversTable, Driver>(table),
                  $$DriversTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({raceResultsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (raceResultsRefs) db.raceResults],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (raceResultsRefs)
                    await $_getPrefetchedDataByColumns<
                      Driver,
                      $DriversTable,
                      RaceResult,
                      $RaceResultsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DriversTableReferences
                          ._raceResultsRefsTable(db),
                      managerFromTypedResult: (p0) => $$DriversTableReferences(
                        db,
                        table,
                        p0,
                      ).raceResultsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'driver_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DriversTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DriversTable,
      Driver,
      $$DriversTableFilterComposer,
      $$DriversTableOrderingComposer,
      $$DriversTableAnnotationComposer,
      $$DriversTableCreateCompanionBuilder,
      $$DriversTableUpdateCompanionBuilder,
      (Driver, $$DriversTableReferences),
      Driver,
      PrefetchHooks Function({bool raceResultsRefs})
    >;
typedef $$RacesTableCreateCompanionBuilder = RacesCompanion Function({
  Value<int> id,
  required String name,
  Value<String> venue,
  Value<String?> raceDate,
  Value<String> trackCode,
  Value<int?> trackLengthMeters,
  Value<String?> configurationNote,
  Value<DateTime> createdAt,
});
typedef $$RacesTableUpdateCompanionBuilder = RacesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> venue,
  Value<String?> raceDate,
  Value<String> trackCode,
  Value<int?> trackLengthMeters,
  Value<String?> configurationNote,
  Value<DateTime> createdAt,
});

final class $$RacesTableReferences
    extends BaseReferences<_$AppDatabase, $RacesTable, Race> {
  $$RacesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RaceResultsTable, List<RaceResult>>
  _raceResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.raceResults,
    aliasName: 'races__id__race_results__race_id',
  );

  $$RaceResultsTableProcessedTableManager get raceResultsRefs {
    final manager = $$RaceResultsTableTableManager(
      $_db,
      $_db.raceResults,
    ).filter((f) => f.raceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_raceResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ImportBatchesTable, List<ImportBatch>>
  _importBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.importBatches,
    aliasName: 'races__id__import_batches__race_id',
  );

  $$ImportBatchesTableProcessedTableManager get importBatchesRefs {
    final manager = $$ImportBatchesTableTableManager(
      $_db,
      $_db.importBatches,
    ).filter((f) => f.raceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_importBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RacesTableFilterComposer extends Composer<_$AppDatabase, $RacesTable> {
  $$RacesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raceDate => $composableBuilder(
    column: $table.raceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackCode => $composableBuilder(
    column: $table.trackCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackLengthMeters => $composableBuilder(
    column: $table.trackLengthMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configurationNote => $composableBuilder(
    column: $table.configurationNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> raceResultsRefs(
    Expression<bool> Function($$RaceResultsTableFilterComposer f) f,
  ) {
    final $$RaceResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.raceResults,
      getReferencedColumn: (t) => t.raceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RaceResultsTableFilterComposer(
            $db: $db,
            $table: $db.raceResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> importBatchesRefs(
    Expression<bool> Function($$ImportBatchesTableFilterComposer f) f,
  ) {
    final $$ImportBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.importBatches,
      getReferencedColumn: (t) => t.raceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchesTableFilterComposer(
            $db: $db,
            $table: $db.importBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RacesTableOrderingComposer
    extends Composer<_$AppDatabase, $RacesTable> {
  $$RacesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raceDate => $composableBuilder(
    column: $table.raceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackCode => $composableBuilder(
    column: $table.trackCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackLengthMeters => $composableBuilder(
    column: $table.trackLengthMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configurationNote => $composableBuilder(
    column: $table.configurationNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RacesTable> {
  $$RacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumn<String> get raceDate =>
      $composableBuilder(column: $table.raceDate, builder: (column) => column);

  GeneratedColumn<String> get trackCode =>
      $composableBuilder(column: $table.trackCode, builder: (column) => column);

  GeneratedColumn<int> get trackLengthMeters => $composableBuilder(
    column: $table.trackLengthMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configurationNote => $composableBuilder(
    column: $table.configurationNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> raceResultsRefs<T extends Object>(
    Expression<T> Function($$RaceResultsTableAnnotationComposer a) f,
  ) {
    final $$RaceResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.raceResults,
      getReferencedColumn: (t) => t.raceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RaceResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.raceResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> importBatchesRefs<T extends Object>(
    Expression<T> Function($$ImportBatchesTableAnnotationComposer a) f,
  ) {
    final $$ImportBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.importBatches,
      getReferencedColumn: (t) => t.raceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.importBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RacesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RacesTable,
          Race,
          $$RacesTableFilterComposer,
          $$RacesTableOrderingComposer,
          $$RacesTableAnnotationComposer,
          $$RacesTableCreateCompanionBuilder,
          $$RacesTableUpdateCompanionBuilder,
          (Race, $$RacesTableReferences),
          Race,
          PrefetchHooks Function({bool raceResultsRefs, bool importBatchesRefs})
        > {
  $$RacesTableTableManager(_$AppDatabase db, $RacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> venue = const Value.absent(),
                Value<String?> raceDate = const Value.absent(),
                Value<String> trackCode = const Value.absent(),
                Value<int?> trackLengthMeters = const Value.absent(),
                Value<String?> configurationNote = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RacesCompanion(
                id: id,
                name: name,
                venue: venue,
                raceDate: raceDate,
                trackCode: trackCode,
                trackLengthMeters: trackLengthMeters,
                configurationNote: configurationNote,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> venue = const Value.absent(),
                Value<String?> raceDate = const Value.absent(),
                Value<String> trackCode = const Value.absent(),
                Value<int?> trackLengthMeters = const Value.absent(),
                Value<String?> configurationNote = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RacesCompanion.insert(
                id: id,
                name: name,
                venue: venue,
                raceDate: raceDate,
                trackCode: trackCode,
                trackLengthMeters: trackLengthMeters,
                configurationNote: configurationNote,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RacesTable, Race>(table),
                  $$RacesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({raceResultsRefs = false, importBatchesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (raceResultsRefs) db.raceResults,
                    if (importBatchesRefs) db.importBatches,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (raceResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          Race,
                          $RacesTable,
                          RaceResult,
                          $RaceResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RacesTableReferences
                              ._raceResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RacesTableReferences(
                                db,
                                table,
                                p0,
                              ).raceResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'race_id',
                          typedResults: items,
                        ),
                      if (importBatchesRefs)
                        await $_getPrefetchedDataByColumns<
                          Race,
                          $RacesTable,
                          ImportBatch,
                          $ImportBatchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RacesTableReferences
                              ._importBatchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RacesTableReferences(
                                db,
                                table,
                                p0,
                              ).importBatchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'race_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RacesTable,
      Race,
      $$RacesTableFilterComposer,
      $$RacesTableOrderingComposer,
      $$RacesTableAnnotationComposer,
      $$RacesTableCreateCompanionBuilder,
      $$RacesTableUpdateCompanionBuilder,
      (Race, $$RacesTableReferences),
      Race,
      PrefetchHooks Function({bool raceResultsRefs, bool importBatchesRefs})
    >;
typedef $$RaceResultsTableCreateCompanionBuilder =
    RaceResultsCompanion Function({
      Value<int> id,
      required int raceId,
      required int driverId,
      required int position,
      Value<double> points,
      Value<String?> bestLap,
      Value<int?> bestLapMs,
      Value<String?> sourceFile,
      Value<String?> importBatchId,
    });
typedef $$RaceResultsTableUpdateCompanionBuilder =
    RaceResultsCompanion Function({
      Value<int> id,
      Value<int> raceId,
      Value<int> driverId,
      Value<int> position,
      Value<double> points,
      Value<String?> bestLap,
      Value<int?> bestLapMs,
      Value<String?> sourceFile,
      Value<String?> importBatchId,
    });

final class $$RaceResultsTableReferences
    extends BaseReferences<_$AppDatabase, $RaceResultsTable, RaceResult> {
  $$RaceResultsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RacesTable _raceIdTable(_$AppDatabase db) =>
      db.races.createAlias('race_results__race_id__races__id');

  $$RacesTableProcessedTableManager get raceId {
    final $_column = $_itemColumn<int>('race_id')!;

    final manager = $$RacesTableTableManager(
      $_db,
      $_db.races,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_raceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DriversTable _driverIdTable(_$AppDatabase db) =>
      db.drivers.createAlias('race_results__driver_id__drivers__id');

  $$DriversTableProcessedTableManager get driverId {
    final $_column = $_itemColumn<int>('driver_id')!;

    final manager = $$DriversTableTableManager(
      $_db,
      $_db.drivers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_driverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RaceResultsTableFilterComposer
    extends Composer<_$AppDatabase, $RaceResultsTable> {
  $$RaceResultsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bestLap => $composableBuilder(
    column: $table.bestLap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestLapMs => $composableBuilder(
    column: $table.bestLapMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => ColumnFilters(column),
  );

  $$RacesTableFilterComposer get raceId {
    final $$RacesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.raceId,
      referencedTable: $db.races,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RacesTableFilterComposer(
            $db: $db,
            $table: $db.races,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DriversTableFilterComposer get driverId {
    final $$DriversTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.driverId,
      referencedTable: $db.drivers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriversTableFilterComposer(
            $db: $db,
            $table: $db.drivers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RaceResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $RaceResultsTable> {
  $$RaceResultsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bestLap => $composableBuilder(
    column: $table.bestLap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestLapMs => $composableBuilder(
    column: $table.bestLapMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => ColumnOrderings(column),
  );

  $$RacesTableOrderingComposer get raceId {
    final $$RacesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.raceId,
      referencedTable: $db.races,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RacesTableOrderingComposer(
            $db: $db,
            $table: $db.races,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DriversTableOrderingComposer get driverId {
    final $$DriversTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.driverId,
      referencedTable: $db.drivers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriversTableOrderingComposer(
            $db: $db,
            $table: $db.drivers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RaceResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RaceResultsTable> {
  $$RaceResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get bestLap =>
      $composableBuilder(column: $table.bestLap, builder: (column) => column);

  GeneratedColumn<int> get bestLapMs =>
      $composableBuilder(column: $table.bestLapMs, builder: (column) => column);

  GeneratedColumn<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => column,
  );

  $$RacesTableAnnotationComposer get raceId {
    final $$RacesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.raceId,
      referencedTable: $db.races,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RacesTableAnnotationComposer(
            $db: $db,
            $table: $db.races,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DriversTableAnnotationComposer get driverId {
    final $$DriversTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.driverId,
      referencedTable: $db.drivers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriversTableAnnotationComposer(
            $db: $db,
            $table: $db.drivers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RaceResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RaceResultsTable,
          RaceResult,
          $$RaceResultsTableFilterComposer,
          $$RaceResultsTableOrderingComposer,
          $$RaceResultsTableAnnotationComposer,
          $$RaceResultsTableCreateCompanionBuilder,
          $$RaceResultsTableUpdateCompanionBuilder,
          (RaceResult, $$RaceResultsTableReferences),
          RaceResult,
          PrefetchHooks Function({bool raceId, bool driverId})
        > {
  $$RaceResultsTableTableManager(_$AppDatabase db, $RaceResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RaceResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RaceResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RaceResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> raceId = const Value.absent(),
                Value<int> driverId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<String?> bestLap = const Value.absent(),
                Value<int?> bestLapMs = const Value.absent(),
                Value<String?> sourceFile = const Value.absent(),
                Value<String?> importBatchId = const Value.absent(),
              }) => RaceResultsCompanion(
                id: id,
                raceId: raceId,
                driverId: driverId,
                position: position,
                points: points,
                bestLap: bestLap,
                bestLapMs: bestLapMs,
                sourceFile: sourceFile,
                importBatchId: importBatchId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int raceId,
                required int driverId,
                required int position,
                Value<double> points = const Value.absent(),
                Value<String?> bestLap = const Value.absent(),
                Value<int?> bestLapMs = const Value.absent(),
                Value<String?> sourceFile = const Value.absent(),
                Value<String?> importBatchId = const Value.absent(),
              }) => RaceResultsCompanion.insert(
                id: id,
                raceId: raceId,
                driverId: driverId,
                position: position,
                points: points,
                bestLap: bestLap,
                bestLapMs: bestLapMs,
                sourceFile: sourceFile,
                importBatchId: importBatchId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RaceResultsTable, RaceResult>(table),
                  $$RaceResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({raceId = false, driverId = false}) {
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
                    if (raceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.raceId,
                        referencedTable: $$RaceResultsTableReferences
                            ._raceIdTable(db),
                        referencedColumn: $$RaceResultsTableReferences
                            ._raceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (driverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.driverId,
                        referencedTable: $$RaceResultsTableReferences
                            ._driverIdTable(db),
                        referencedColumn: $$RaceResultsTableReferences
                            ._driverIdTable(db)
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

typedef $$RaceResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RaceResultsTable,
      RaceResult,
      $$RaceResultsTableFilterComposer,
      $$RaceResultsTableOrderingComposer,
      $$RaceResultsTableAnnotationComposer,
      $$RaceResultsTableCreateCompanionBuilder,
      $$RaceResultsTableUpdateCompanionBuilder,
      (RaceResult, $$RaceResultsTableReferences),
      RaceResult,
      PrefetchHooks Function({bool raceId, bool driverId})
    >;
typedef $$ImportBatchesTableCreateCompanionBuilder =
    ImportBatchesCompanion Function({
      required String id,
      required int raceId,
      required String sourceFile,
      Value<DateTime> importedAt,
      required int insertedRows,
      Value<bool> createdRace,
      Value<int> rowid,
    });
typedef $$ImportBatchesTableUpdateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<String> id,
      Value<int> raceId,
      Value<String> sourceFile,
      Value<DateTime> importedAt,
      Value<int> insertedRows,
      Value<bool> createdRace,
      Value<int> rowid,
    });

final class $$ImportBatchesTableReferences
    extends BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatch> {
  $$ImportBatchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RacesTable _raceIdTable(_$AppDatabase db) =>
      db.races.createAlias('import_batches__race_id__races__id');

  $$RacesTableProcessedTableManager get raceId {
    final $_column = $_itemColumn<int>('race_id')!;

    final manager = $$RacesTableTableManager(
      $_db,
      $_db.races,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_raceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ImportBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get insertedRows => $composableBuilder(
    column: $table.insertedRows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get createdRace => $composableBuilder(
    column: $table.createdRace,
    builder: (column) => ColumnFilters(column),
  );

  $$RacesTableFilterComposer get raceId {
    final $$RacesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.raceId,
      referencedTable: $db.races,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RacesTableFilterComposer(
            $db: $db,
            $table: $db.races,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get insertedRows => $composableBuilder(
    column: $table.insertedRows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get createdRace => $composableBuilder(
    column: $table.createdRace,
    builder: (column) => ColumnOrderings(column),
  );

  $$RacesTableOrderingComposer get raceId {
    final $$RacesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.raceId,
      referencedTable: $db.races,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RacesTableOrderingComposer(
            $db: $db,
            $table: $db.races,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get insertedRows => $composableBuilder(
    column: $table.insertedRows,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get createdRace => $composableBuilder(
    column: $table.createdRace,
    builder: (column) => column,
  );

  $$RacesTableAnnotationComposer get raceId {
    final $$RacesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.raceId,
      referencedTable: $db.races,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RacesTableAnnotationComposer(
            $db: $db,
            $table: $db.races,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportBatchesTable,
          ImportBatch,
          $$ImportBatchesTableFilterComposer,
          $$ImportBatchesTableOrderingComposer,
          $$ImportBatchesTableAnnotationComposer,
          $$ImportBatchesTableCreateCompanionBuilder,
          $$ImportBatchesTableUpdateCompanionBuilder,
          (ImportBatch, $$ImportBatchesTableReferences),
          ImportBatch,
          PrefetchHooks Function({bool raceId})
        > {
  $$ImportBatchesTableTableManager(_$AppDatabase db, $ImportBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> raceId = const Value.absent(),
                Value<String> sourceFile = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<int> insertedRows = const Value.absent(),
                Value<bool> createdRace = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchesCompanion(
                id: id,
                raceId: raceId,
                sourceFile: sourceFile,
                importedAt: importedAt,
                insertedRows: insertedRows,
                createdRace: createdRace,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int raceId,
                required String sourceFile,
                Value<DateTime> importedAt = const Value.absent(),
                required int insertedRows,
                Value<bool> createdRace = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchesCompanion.insert(
                id: id,
                raceId: raceId,
                sourceFile: sourceFile,
                importedAt: importedAt,
                insertedRows: insertedRows,
                createdRace: createdRace,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportBatchesTable, ImportBatch>(table),
                  $$ImportBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({raceId = false}) {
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
                    if (raceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.raceId,
                        referencedTable: $$ImportBatchesTableReferences
                            ._raceIdTable(db),
                        referencedColumn: $$ImportBatchesTableReferences
                            ._raceIdTable(db)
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

typedef $$ImportBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportBatchesTable,
      ImportBatch,
      $$ImportBatchesTableFilterComposer,
      $$ImportBatchesTableOrderingComposer,
      $$ImportBatchesTableAnnotationComposer,
      $$ImportBatchesTableCreateCompanionBuilder,
      $$ImportBatchesTableUpdateCompanionBuilder,
      (ImportBatch, $$ImportBatchesTableReferences),
      ImportBatch,
      PrefetchHooks Function({bool raceId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DriversTableTableManager get drivers =>
      $$DriversTableTableManager(_db, _db.drivers);
  $$RacesTableTableManager get races =>
      $$RacesTableTableManager(_db, _db.races);
  $$RaceResultsTableTableManager get raceResults =>
      $$RaceResultsTableTableManager(_db, _db.raceResults);
  $$ImportBatchesTableTableManager get importBatches =>
      $$ImportBatchesTableTableManager(_db, _db.importBatches);
}
