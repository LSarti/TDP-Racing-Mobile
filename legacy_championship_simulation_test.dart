import 'package:flutter_test/flutter_test.dart';
import 'package:tdp_racing_next/domain/legacy_championship_simulation.dart';

Map<String, Object?> _legacyInput({
  required List<String> pilots,
  required List<Map<String, Object?>> results,
  int totalRaces = 1,
  int simulations = 500,
}) => <String, Object?>{
  'pilots': pilots,
  'races': <String>['KGV 04/25'],
  'results': results,
  'totalRaces': totalRaces,
  'simulations': simulations,
};

void main() {
  group('Modelo clássico / Bootstrap histórico', () {
    test('divide igualmente a chance quando o campeonato termina empatado', () {
      final result = runLegacyBootstrapSimulation(
        _legacyInput(
          pilots: const ['A', 'B'],
          results: const [
            {'pilot': 'A', 'race': 'KGV 04/25', 'points': 7.0},
            {'pilot': 'B', 'race': 'KGV 04/25', 'points': 7.0},
          ],
        ),
      );
      final projections = (result['pilots'] as List)
          .map((item) => Map<String, Object?>.from(item as Map))
          .toList();
      expect(projections[0]['titleProbability'], 50.0);
      expect(projections[1]['titleProbability'], 50.0);
    });

    test('reamostra pontos históricos para a etapa futura', () {
      final result = runLegacyBootstrapSimulation(
        _legacyInput(
          pilots: const ['LUCAS'],
          totalRaces: 2,
          results: const [
            {'pilot': 'LUCAS', 'race': 'KGV 04/25', 'points': 9.0},
          ],
        ),
      );
      final projection = Map<String, Object?>.from(
        (result['pilots'] as List).single as Map,
      );
      expect(projection['currentPoints'], 9.0);
      expect(projection['projectedPoints'], 18.0);
      expect(projection['titleProbability'], 100.0);
      expect(projection['expectedParticipation'], 1.0);
    });

    test('é determinístico para a mesma entrada', () {
      final input = _legacyInput(
        pilots: const ['A', 'B'],
        totalRaces: 3,
        results: const [
          {'pilot': 'A', 'race': 'KGV 04/25', 'points': 10.0},
          {'pilot': 'B', 'race': 'KGV 04/25', 'points': 7.0},
        ],
      );
      expect(
        runLegacyBootstrapSimulation(input),
        equals(runLegacyBootstrapSimulation(input)),
      );
    });
  });
}
