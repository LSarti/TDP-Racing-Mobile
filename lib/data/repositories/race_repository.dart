import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';
import 'package:tdp_racing_next/domain/race_models.dart';
import 'package:uuid/uuid.dart';

class RaceRepository {
  RaceRepository(this.db);

  final AppDatabase db;
  static const Uuid _uuid = Uuid();

  Future<void> seedIfEmpty() async {
    final existingDrivers = await db.select(db.drivers).get();
    final existingRaces = await db.select(db.races).get();
    final existingResults = await db.select(db.raceResults).get();
    // Never seed over a partially populated database. This protects user data
    // after an interrupted migration or manual recovery.
    if (existingDrivers.isNotEmpty ||
        existingRaces.isNotEmpty ||
        existingResults.isNotEmpty) {
      return;
    }

    final raw = await rootBundle.loadString('assets/seed_data.json');
    final seed = jsonDecode(raw) as Map<String, dynamic>;
    final raceNames = (seed['raceOrder'] as List<dynamic>).cast<String>();
    final photoMap = Map<String, dynamic>.from(seed['photos'] as Map);
    final sourceRows = (seed['data'] as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    await db.transaction(() async {
      final driverIds = <String, int>{};
      final driverNames =
          sourceRows
              .map((row) => row['piloto'].toString().trim().toUpperCase())
              .toSet()
              .toList()
            ..sort();

      for (final name in driverNames) {
        final id = await db
            .into(db.drivers)
            .insert(
              DriversCompanion.insert(
                name: name,
                photoUrl: Value(photoMap[name]?.toString()),
              ),
            );
        driverIds[name] = id;
      }

      final raceIds = <String, int>{};
      for (final raceName in raceNames) {
        final isDream = raceName.toUpperCase().contains('DREAM');
        final datePart = raceName.split(' ').last;
        final id = await db
            .into(db.races)
            .insert(
              RacesCompanion.insert(
                name: raceName,
                venue: Value(isDream ? 'DREAM CAR' : 'KGV'),
                raceDate: Value(datePart),
                trackCode: Value(isDream ? 'dreamcar' : 'kgv_113'),
                trackLengthMeters: const Value.absent(),
                configurationNote: Value(
                  isDream ? 'Traçado conforme a imagem de referência enviada.' : 'Mapa visual de referência KGV 113. Confirme a configuração de cada etapa.',
                ),
              ),
            );
        raceIds[raceName] = id;
      }

      for (final row in sourceRows) {
        final raceName = row['raceKey'].toString();
        final pilot = row['piloto'].toString().trim().toUpperCase();
        final position = positionFromText(row['posicao']?.toString());
        final lap = row['volta']?.toString();
        await db
            .into(db.raceResults)
            .insert(
              RaceResultsCompanion.insert(
                raceId: raceIds[raceName]!,
                driverId: driverIds[pilot]!,
                position: position,
                points: Value((row['pontos'] as num).toDouble()),
                bestLap: Value(lap),
                bestLapMs: Value(parseLapTimeMs(lap)),
                sourceFile: const Value('seed_data.json'),
              ),
            );
      }
    });
  }

  Future<AppSnapshot> snapshot() async {
    final drivers = await (db.select(
      db.drivers,
    )..orderBy([(table) => OrderingTerm.asc(table.name)])).get();
    final races =
        await (db.select(db.races)..orderBy([
              (table) => OrderingTerm.asc(table.createdAt),
              (table) => OrderingTerm.asc(table.id),
            ]))
            .get();
    final results = await (db.select(
      db.raceResults,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
    return AppSnapshot(drivers: drivers, races: races, results: results);
  }

  Future<ImportSummary> commitImport({
    required String raceName,
    required String venue,
    required String raceDate,
    required String trackCode,
    required String sourceFile,
    required List<ImportDraftRow> rows,
    required Map<String, String?> driverLinks,
    required Map<String, String> photoPaths,
  }) async {
    final selectedRows = rows.where((row) => row.include).toList();
    if (selectedRows.isEmpty) {
      throw StateError('Selecione pelo menos um resultado para importar.');
    }

    final batchId = _uuid.v4();
    return db.transaction(() async {
      final existingRace =
          await (db.select(db.races)
                ..where((table) => table.name.equals(raceName.trim())))
              .getSingleOrNull();
      final createdRace = existingRace == null;
      final raceId =
          existingRace?.id ??
          await db
              .into(db.races)
              .insert(
                RacesCompanion.insert(
                  name: raceName.trim(),
                  venue: Value(venue),
                  raceDate: Value(raceDate),
                  trackCode: Value(trackCode),
                  trackLengthMeters: Value(trackCode == 'kgv_113' ? 865 : null),
                  configurationNote: Value(
                    trackCode == 'kgv_113'
                        ? 'Traçado 113 • 865 m • confirme se corresponde à etapa.'
                        : 'Traçado Dream Car conforme mapa de referência.',
                  ),
                ),
              );

      final drivers = await db.select(db.drivers).get();
      final driverByName = <String, Driver>{
        for (final driver in drivers) driver.name.toUpperCase(): driver,
      };
      var createdDrivers = 0;
      var insertedRows = 0;
      var skippedDuplicates = 0;

      for (final row in selectedRows) {
        final linkName = driverLinks[row.pilotName];
        final canonicalName = (linkName == null || linkName == '__NEW__')
            ? row.pilotName.trim().toUpperCase()
            : linkName.trim().toUpperCase();
        final existingDriver = driverByName[canonicalName];
        late final Driver resolvedDriver;
        if (existingDriver == null) {
          final newId = await db
              .into(db.drivers)
              .insert(
                DriversCompanion.insert(
                  name: canonicalName,
                  photoPath: Value(photoPaths[row.pilotName]),
                ),
              );
          resolvedDriver = await (db.select(
            db.drivers,
          )..where((table) => table.id.equals(newId))).getSingle();
          driverByName[canonicalName] = resolvedDriver;
          createdDrivers++;
        } else {
          var selectedDriver = existingDriver;
          final photoPath = photoPaths[row.pilotName];
          if (photoPath != null) {
            await (db.update(db.drivers)
                  ..where((table) => table.id.equals(existingDriver.id)))
                .write(DriversCompanion(photoPath: Value(photoPath)));
            selectedDriver = existingDriver.copyWith(
              photoPath: Value(photoPath),
            );
            driverByName[canonicalName] = selectedDriver;
          }
          resolvedDriver = selectedDriver;
        }

        final duplicate =
            await (db.select(db.raceResults)..where(
                  (table) =>
                      table.raceId.equals(raceId) &
                      table.driverId.equals(resolvedDriver.id),
                ))
                .getSingleOrNull();
        if (duplicate != null) {
          skippedDuplicates++;
          continue;
        }
        await db
            .into(db.raceResults)
            .insert(
              RaceResultsCompanion.insert(
                raceId: raceId,
                driverId: resolvedDriver.id,
                position: row.position,
                points: Value(row.points),
                bestLap: Value(row.bestLap),
                bestLapMs: Value(row.bestLapMs),
                sourceFile: Value(sourceFile),
                importBatchId: Value(batchId),
              ),
            );
        insertedRows++;
      }

      if (insertedRows == 0) {
        throw StateError(
          skippedDuplicates > 0
              ? 'Todos os resultados selecionados já existem nessa etapa.'
              : 'Nenhum resultado válido foi importado.',
        );
      }

      await db
          .into(db.importBatches)
          .insert(
            ImportBatchesCompanion.insert(
              id: batchId,
              raceId: raceId,
              sourceFile: sourceFile,
              insertedRows: insertedRows,
              createdRace: Value(createdRace),
            ),
          );
      return ImportSummary(
        batchId: batchId,
        insertedRows: insertedRows,
        skippedDuplicates: skippedDuplicates,
        createdDrivers: createdDrivers,
        createdRace: createdRace,
      );
    });
  }

  Future<List<ImportBatch>> getImportBatches() => (db.select(
    db.importBatches,
  )..orderBy([(table) => OrderingTerm.desc(table.importedAt)])).get();

  Future<void> undoImport(String batchId) async {
    await db.transaction(() async {
      final batch = await (db.select(
        db.importBatches,
      )..where((table) => table.id.equals(batchId))).getSingleOrNull();
      if (batch == null) return;
      await (db.delete(
        db.raceResults,
      )..where((table) => table.importBatchId.equals(batchId))).go();
      await (db.delete(
        db.importBatches,
      )..where((table) => table.id.equals(batchId))).go();
      if (batch.createdRace) {
        final remaining = await (db.select(
          db.raceResults,
        )..where((table) => table.raceId.equals(batch.raceId))).get();
        if (remaining.isEmpty) {
          await (db.delete(
            db.races,
          )..where((table) => table.id.equals(batch.raceId))).go();
        }
      }
    });
  }

  Future<int> createDriver(String name) async {
    final cleaned = name.trim().toUpperCase();
    if (cleaned.isEmpty)
      throw ArgumentError.value(name, 'name', 'Nome obrigatório.');
    return db.into(db.drivers).insert(DriversCompanion.insert(name: cleaned));
  }

  Future<void> updateDriverPhoto(int driverId, String path) async {
    await (db.update(db.drivers)..where((table) => table.id.equals(driverId)))
        .write(DriversCompanion(photoPath: Value(path)));
  }

  Future<Map<String, dynamic>> backupPayload() async {
    final current = await snapshot();
    // Keep the generated Drift row type explicit. Without this annotation,
    // older analyzer inference can widen the callback element to Object?.
    final List<ImportBatch> batches = await getImportBatches();
    final serializedBatches = <Map<String, dynamic>>[];
    for (final ImportBatch batch in batches) {
      serializedBatches.add(<String, dynamic>{
        'id': batch.id,
        'raceId': batch.raceId,
        'sourceFile': batch.sourceFile,
        'importedAt': batch.importedAt.toIso8601String(),
        'insertedRows': batch.insertedRows,
        'createdRace': batch.createdRace,
      });
    }
    return <String, dynamic>{
      'format': 'tdp-racing-backup',
      'schemaVersion': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'drivers': current.drivers
          .map(
            (driver) => <String, dynamic>{
              'id': driver.id,
              'name': driver.name,
              'photoPath': driver.photoPath,
              'photoUrl': driver.photoUrl,
              'isActive': driver.isActive,
            },
          )
          .toList(),
      'races': current.races
          .map(
            (race) => <String, dynamic>{
              'id': race.id,
              'name': race.name,
              'venue': race.venue,
              'raceDate': race.raceDate,
              'trackCode': race.trackCode,
              'trackLengthMeters': race.trackLengthMeters,
              'configurationNote': race.configurationNote,
            },
          )
          .toList(),
      'results': current.results
          .map(
            (row) => <String, dynamic>{
              'id': row.id,
              'raceId': row.raceId,
              'driverId': row.driverId,
              'position': row.position,
              'points': row.points,
              'bestLap': row.bestLap,
              'bestLapMs': row.bestLapMs,
              'sourceFile': row.sourceFile,
              'importBatchId': row.importBatchId,
            },
          )
          .toList(),
      'importBatches': serializedBatches,
    };
  }

  Map<String, dynamic> _convertLegacyBackup(Map<String, dynamic> payload) {
    final rawData = payload['data'];
    final rawRaceOrder = payload['raceOrder'];
    if (rawData is! List || rawRaceOrder is! List) {
      throw const FormatException(
        'Este arquivo não é um backup TDP Racing compatível.',
      );
    }
    final photos = Map<String, dynamic>.from(
      payload['photos'] as Map? ?? const {},
    );
    final rows = rawData
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final names =
        rows
            .map((row) => row['piloto'].toString().trim().toUpperCase())
            .toSet()
            .toList()
          ..sort();
    final drivers = <Map<String, dynamic>>[];
    final driverIds = <String, int>{};
    for (var index = 0; index < names.length; index++) {
      final name = names[index];
      driverIds[name] = index + 1;
      drivers.add(<String, dynamic>{
        'id': index + 1,
        'name': name,
        'photoPath': null,
        'photoUrl': photos[name]?.toString(),
        'isActive': true,
      });
    }
    final races = <Map<String, dynamic>>[];
    final raceIds = <String, int>{};
    final raceNames = rawRaceOrder.map((value) => value.toString()).toList();
    for (var index = 0; index < raceNames.length; index++) {
      final name = raceNames[index];
      final isDream = name.toUpperCase().contains('DREAM');
      raceIds[name] = index + 1;
      races.add(<String, dynamic>{
        'id': index + 1,
        'name': name,
        'venue': isDream ? 'DREAM CAR' : 'KGV',
        'raceDate': name.split(' ').last,
        'trackCode': isDream ? 'dreamcar' : 'kgv_113',
        'trackLengthMeters': null,
        'configurationNote': isDream
            ? 'Traçado Dream Car conforme referência.'
            : 'Traçado KGV de referência; confirme a configuração histórica.',
      });
    }
    final results = <Map<String, dynamic>>[];
    for (final row in rows) {
      final pilot = row['piloto'].toString().trim().toUpperCase();
      final raceName = row['raceKey'].toString();
      if (!driverIds.containsKey(pilot) || !raceIds.containsKey(raceName))
        continue;
      final position = positionFromText(row['posicao']?.toString());
      final lap = row['volta']?.toString();
      final points = row['pontos'] is num
          ? (row['pontos'] as num).toDouble()
          : pointsForPosition(position).toDouble();
      results.add(<String, dynamic>{
        'id': results.length + 1,
        'raceId': raceIds[raceName],
        'driverId': driverIds[pilot],
        'position': position,
        'points': points,
        'bestLap': lap,
        'bestLapMs': parseLapTimeMs(lap),
        'sourceFile': 'backup legado',
        'importBatchId': null,
      });
    }
    return <String, dynamic>{
      'format': 'tdp-racing-backup',
      'schemaVersion': 1,
      'drivers': drivers,
      'races': races,
      'results': results,
      'importBatches': <dynamic>[],
    };
  }

  Future<void> restorePayload(Map<String, dynamic> payload) async {
    final normalized = payload['format'] == 'tdp-racing-backup'
        ? payload
        : _convertLegacyBackup(payload);
    final drivers = (normalized['drivers'] as List<dynamic>?) ?? const [];
    final races = (normalized['races'] as List<dynamic>?) ?? const [];
    final results = (normalized['results'] as List<dynamic>?) ?? const [];
    final batches = (normalized['importBatches'] as List<dynamic>?) ?? const [];

    if (drivers.isEmpty || races.isEmpty) {
      throw const FormatException(
        'O backup precisa conter pilotos e corridas.',
      );
    }
    final driverIds = drivers.map((item) => (item as Map)['id'] as int).toSet();
    final raceIds = races.map((item) => (item as Map)['id'] as int).toSet();
    for (final item in results) {
      final row = Map<String, dynamic>.from(item as Map);
      if (!driverIds.contains(row['driverId']) ||
          !raceIds.contains(row['raceId'])) {
        throw const FormatException(
          'O backup contém resultados ligados a pilotos ou corridas inexistentes.',
        );
      }
    }
    for (final item in batches) {
      final row = Map<String, dynamic>.from(item as Map);
      if (!raceIds.contains(row['raceId'])) {
        throw const FormatException(
          'O backup contém um lote ligado a uma corrida inexistente.',
        );
      }
    }

    await db.transaction(() async {
      await db.delete(db.raceResults).go();
      await db.delete(db.importBatches).go();
      await db.delete(db.races).go();
      await db.delete(db.drivers).go();

      for (final item in drivers) {
        final row = Map<String, dynamic>.from(item as Map);
        await db
            .into(db.drivers)
            .insert(
              DriversCompanion.insert(
                id: Value(row['id'] as int),
                name: row['name'] as String,
                photoPath: Value(row['photoPath'] as String?),
                photoUrl: Value(row['photoUrl'] as String?),
                isActive: Value(row['isActive'] as bool? ?? true),
              ),
            );
      }
      for (final item in races) {
        final row = Map<String, dynamic>.from(item as Map);
        await db
            .into(db.races)
            .insert(
              RacesCompanion.insert(
                id: Value(row['id'] as int),
                name: row['name'] as String,
                venue: Value(row['venue'] as String? ?? 'KGV'),
                raceDate: Value(row['raceDate'] as String?),
                trackCode: Value(row['trackCode'] as String? ?? 'kgv_113'),
                trackLengthMeters: Value(row['trackLengthMeters'] as int?),
                configurationNote: Value(row['configurationNote'] as String?),
              ),
            );
      }
      for (final item in results) {
        final row = Map<String, dynamic>.from(item as Map);
        await db
            .into(db.raceResults)
            .insert(
              RaceResultsCompanion.insert(
                id: Value(row['id'] as int),
                raceId: row['raceId'] as int,
                driverId: row['driverId'] as int,
                position: row['position'] as int,
                points: Value((row['points'] as num).toDouble()),
                bestLap: Value(row['bestLap'] as String?),
                bestLapMs: Value(row['bestLapMs'] as int?),
                sourceFile: Value(row['sourceFile'] as String?),
                importBatchId: Value(row['importBatchId'] as String?),
              ),
            );
      }
      for (final item in batches) {
        final row = Map<String, dynamic>.from(item as Map);
        await db
            .into(db.importBatches)
            .insert(
              ImportBatchesCompanion.insert(
                id: row['id'] as String,
                raceId: row['raceId'] as int,
                sourceFile: row['sourceFile'] as String,
                importedAt: Value(
                  DateTime.tryParse(row['importedAt']?.toString() ?? '') ??
                      DateTime.now(),
                ),
                insertedRows: row['insertedRows'] as int,
                createdRace: Value(row['createdRace'] as bool? ?? false),
              ),
            );
      }
    });
  }
}
