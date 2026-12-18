import 'package:tdp_racing_next/data/database/app_database.dart';

class AppSnapshot {
  const AppSnapshot({
    required this.drivers,
    required this.races,
    required this.results,
    this.trackImages = const <String, String>{},
  });

  final List<Driver> drivers;
  final List<Race> races;
  final List<RaceResult> results;
  final Map<String, String> trackImages;

  /// Fastest valid lap per race. Ties use the first persisted result,
  /// matching the dashboard's stable sort for historical +1-point bonuses.
  Map<int, RaceResult> get bestLapWinnerByRace {
    final winners = <int, RaceResult>{};
    for (final row in results) {
      final lap = row.bestLapMs;
      if (lap == null) continue;
      final current = winners[row.raceId];
      if (current == null || lap < current.bestLapMs!) {
        winners[row.raceId] = row;
      }
    }
    return winners;
  }

  bool isBestLapWinner(RaceResult row) =>
      bestLapWinnerByRace[row.raceId]?.id == row.id;

  /// Base position points plus the dashboard's +1 fastest-lap bonus.
  double pointsForResult(RaceResult row) =>
      row.points + (isBestLapWinner(row) ? 1.0 : 0.0);

  List<DriverStanding> get standings {
    final result = <DriverStanding>[];
    final bestLapWinners = bestLapWinnerByRace;
    for (final driver in drivers) {
      final rows = results.where((row) => row.driverId == driver.id).toList();
      if (rows.isEmpty) continue;
      final laps =
          rows
              .where((row) => row.bestLapMs != null && row.bestLapMs! > 0)
              .map((row) => row.bestLapMs!)
              .toList()
            ..sort();
      result.add(
        DriverStanding(
          driver: driver,
          points: rows.fold<double>(
            0,
            (sum, row) =>
                sum +
                row.points +
                (bestLapWinners[row.raceId]?.id == row.id ? 1.0 : 0.0),
          ),
          starts: rows.length,
          wins: rows.where((row) => row.position == 1).length,
          podiums: rows.where((row) => row.position <= 3).length,
          bestLapMs: laps.isEmpty ? null : laps.first,
          raceResults: rows,
        ),
      );
    }
    result.sort((a, b) {
      final points = b.points.compareTo(a.points);
      return points != 0 ? points : a.driver.name.compareTo(b.driver.name);
    });
    return result;
  }

  Driver? driverById(int id) {
    for (final driver in drivers) {
      if (driver.id == id) return driver;
    }
    return null;
  }

  Race? raceById(int id) {
    for (final race in races) {
      if (race.id == id) return race;
    }
    return null;
  }

  List<RaceResult> resultsForRace(int raceId) =>
      results.where((row) => row.raceId == raceId).toList()
        ..sort((a, b) => a.position.compareTo(b.position));
}

class DriverStanding {
  const DriverStanding({
    required this.driver,
    required this.points,
    required this.starts,
    required this.wins,
    required this.podiums,
    required this.bestLapMs,
    required this.raceResults,
  });

  final Driver driver;
  final double points;
  final int starts;
  final int wins;
  final int podiums;
  final int? bestLapMs;
  final List<RaceResult> raceResults;
}

class ImportDraftRow {
  ImportDraftRow({
    required this.pilotName,
    required this.position,
    required this.points,
    required this.bestLap,
    required this.bestLapMs,
    this.include = true,
  });

  final String pilotName;
  final int position;
  final double points;
  final String? bestLap;
  final int? bestLapMs;
  bool include;
}

class ImportSummary {
  const ImportSummary({
    required this.batchId,
    required this.insertedRows,
    required this.skippedDuplicates,
    required this.createdDrivers,
    required this.createdRace,
  });

  final String batchId;
  final int insertedRows;
  final int skippedDuplicates;
  final int createdDrivers;
  final bool createdRace;
}
