import 'package:flutter_test/flutter_test.dart';
import 'package:tdp_racing_next/domain/championship_simulation.dart';

Map<String, Object?> _input({
  required List<String> pilots,
  required List<Map<String, Object?>> results,
  int totalRaces = 1,
  int prior = 3,
  int simulations = 10000,
}) {
  return <String, Object?>{
    'pilots': pilots,
    'races': <String>['KGV 04/25'],
    'results': results,
    'totalRaces': totalRaces,
    'prior': prior,
    'simulations': simulations,
  };
}

void main() {
  group('Modelo COPA TDP / dashboard', () {
    test('concede +1 ponto histórico para a melhor volta da etapa', () {
      final result = runDashboardMonteCarlo(
        _input(
          pilots: const ['A', 'B'],
          results: const [
            {
              'pilot': 'A',
              'race': 'KGV 04/25',
              'position': 1,
              'points': 8.0,
              'lapTimeMs': 65000,
            },
            {
              'pilot': 'B',
              'race': 'KGV 04/25',
              'position': 2,
              'points': 8.0,
              'lapTimeMs': 64000,
            },
          ],
        ),
      );

      final projections = (result['pilots'] as List)
          .map((row) => Map<String, Object?>.from(row as Map))
          .toList();
      final winner = projections.firstWhere((row) => row['pilot'] == 'B');
      expect(winner['currentPoints'], 9.0);
      expect(winner['titleProbability'], 100.0);
    });

    test('divide igualmente a chance de título em empate de pontos', () {
      final result = runDashboardMonteCarlo(
        _input(
          pilots: const ['A', 'B'],
          results: const [
            {
              'pilot': 'A',
              'race': 'KGV 04/25',
              'position': 1,
              'points': 7.0,
              'lapTimeMs': null,
            },
            {
              'pilot': 'B',
              'race': 'KGV 04/25',
              'position': 2,
              'points': 7.0,
              'lapTimeMs': null,
            },
          ],
        ),
      );

      final projections = (result['pilots'] as List)
          .map((row) => Map<String, Object?>.from(row as Map))
          .toList();
      expect(projections[0]['titleProbability'], 50.0);
      expect(projections[1]['titleProbability'], 50.0);
    });

    test('mantém a regra de participação histórica e Berton em 80%', () {
      final result = runDashboardMonteCarlo(
        _input(
          pilots: const ['BERTON', 'LUCAS'],
          totalRaces: 2,
          results: const [
            {
              'pilot': 'BERTON',
              'race': 'KGV 04/25',
              'position': 1,
              'points': 10.0,
              'lapTimeMs': 65000,
            },
            {
              'pilot': 'LUCAS',
              'race': 'KGV 04/25',
              'position': 2,
              'points': 7.0,
              'lapTimeMs': 66000,
            },
          ],
        ),
      );

      final projections = (result['pilots'] as List)
          .map((row) => Map<String, Object?>.from(row as Map))
          .toList();
      final berton = projections.firstWhere((row) => row['pilot'] == 'BERTON');
      final lucas = projections.firstWhere((row) => row['pilot'] == 'LUCAS');
      expect(berton['participationRate'], 0.8);
      expect(lucas['participationRate'], 1.0);
      expect((berton['expectedParticipation'] as double), closeTo(0.8, 0.04));
      expect(lucas['expectedParticipation'], 1.0);
    });

    test('retorna distribuições e probabilidades que somam 100%', () {
      final result = runDashboardMonteCarlo(
        _input(
          pilots: const ['A', 'B', 'C'],
          totalRaces: 3,
          results: const [
            {
              'pilot': 'A',
              'race': 'KGV 04/25',
              'position': 1,
              'points': 10.0,
              'lapTimeMs': 65000,
            },
            {
              'pilot': 'B',
              'race': 'KGV 04/25',
              'position': 2,
              'points': 7.0,
              'lapTimeMs': 66000,
            },
            {
              'pilot': 'C',
              'race': 'KGV 04/25',
              'position': 3,
              'points': 5.0,
              'lapTimeMs': 67000,
            },
          ],
        ),
      );

      final projections = (result['pilots'] as List)
          .map((row) => Map<String, Object?>.from(row as Map))
          .toList();
      final probabilityTotal = projections.fold<double>(
        0,
        (sum, row) => sum + (row['titleProbability'] as double),
      );
      expect(probabilityTotal, closeTo(100, 0.000001));
      for (final row in projections) {
        expect(row['pointsHistogram'], isA<List<int>>());
        expect(row['positionHistogram'], isA<List<int>>());
        expect(row['participationHistogram'], isA<List<int>>());
        expect(row['bestLapHistogram'], isA<List<int>>());
      }
      expect(result['simulations'], 10000);
      expect(result['prior'], 3);
    });

    test('reproduz o mesmo resultado com a mesma base e Prior', () {
      final input = _input(
        pilots: const ['A', 'B'],
        totalRaces: 3,
        results: const [
          {
            'pilot': 'A',
            'race': 'KGV 04/25',
            'position': 1,
            'points': 10.0,
            'lapTimeMs': 65000,
          },
          {
            'pilot': 'B',
            'race': 'KGV 04/25',
            'position': 2,
            'points': 7.0,
            'lapTimeMs': 66000,
          },
        ],
      );
      final first = runDashboardMonteCarlo(input);
      final second = runDashboardMonteCarlo(input);
      expect(first, equals(second));
    });
  });
}
