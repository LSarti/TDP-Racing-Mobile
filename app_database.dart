import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Drivers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Races extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get venue => text().withDefault(const Constant('KGV'))();
  TextColumn get raceDate => text().nullable()();
  TextColumn get trackCode => text().withDefault(const Constant('kgv_113'))();
  IntColumn get trackLengthMeters => integer().nullable()();
  TextColumn get configurationNote => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class RaceResults extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get raceId =>
      integer().references(Races, #id, onDelete: KeyAction.cascade)();
  IntColumn get driverId =>
      integer().references(Drivers, #id, onDelete: KeyAction.restrict)();
  IntColumn get position => integer()();
  RealColumn get points => real().withDefault(const Constant(0))();
  TextColumn get bestLap => text().nullable()();
  IntColumn get bestLapMs => integer().nullable()();
  TextColumn get sourceFile => text().nullable()();
  TextColumn get importBatchId => text().nullable()();

  // Keep the race/pilot pair unique without relying on Drift's
  // version-specific uniqueKeys generic signature.
  @override
  List<String> get customConstraints => const ['UNIQUE (race_id, driver_id)'];
}

@DataClassName('ImportBatch')
class ImportBatches extends Table {
  TextColumn get id => text()();
  IntColumn get raceId =>
      integer().references(Races, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceFile => text()();
  DateTimeColumn get importedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get insertedRows => integer()();
  BoolColumn get createdRace => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Drivers, Races, RaceResults, ImportBatches])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : super(
        driftDatabase(
          name: 'tdp_racing_next',
          native: DriftNativeOptions(shareAcrossIsolates: true),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA synchronous = NORMAL');
    },
  );
}
