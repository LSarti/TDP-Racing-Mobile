import 'dart:math' as math;

/// Modelo clássico do TDP Racing: reamostragem Bootstrap dos pontos históricos.
///
/// Cada etapa futura é sorteada, para cada piloto, a partir dos pontos que ele
/// já conquistou. A presença é simulada pela frequência de participação
/// observada. Ao contrário do modelo atual, este modelo não normaliza posições,
/// não usa Prior, não separa melhor volta e não aplica pesos de recência.
Map<String, Object?> runLegacyBootstrapSimulation(Map<String, Object?> input) {
  final pilots = List<String>.from(input['pilots'] as List)..sort();
  final races = List<String>.from(input['races'] as List);
  final totalRaces = (input['totalRaces'] as int?) ?? 10;
  final simulations = (input['simulations'] as int?) ?? 20000;
  final rawRows = (input['results'] as List? ?? const [])
      .map((value) => Map<String, Object?>.from(value as Map))
      .toList();

  final remaining = math.max(0, totalRaces - races.length).toInt();
  if (pilots.isEmpty || races.isEmpty || rawRows.isEmpty || simulations <= 0) {
    return <String, Object?>{
      'simulations': simulations,
      'completedRaces': races.length,
      'remainingRaces': remaining,
      'totalRaces': totalRaces,
      'pilots': <Map<String, Object?>>[],
    };
  }

  final pilotIndex = <String, int>{
    for (var i = 0; i < pilots.length; i++) pilots[i]: i,
  };
  final raceSet = races.toSet();
  final histories = List<List<double>>.generate(
    pilots.length,
    (_) => <double>[],
  );
  final currentPoints = List<double>.filled(pilots.length, 0);
  final starts = List<int>.filled(pilots.length, 0);

  for (final row in rawRows) {
    final pilot = row['pilot']?.toString() ?? '';
    final race = row['race']?.toString() ?? '';
    final index = pilotIndex[pilot];
    if (index == null || !raceSet.contains(race)) continue;
    final points = (row['points'] as num?)?.toDouble() ?? 0;
    histories[index].add(points);
    currentPoints[index] += points;
  }

  for (var i = 0; i < histories.length; i++) {
    final raceKeys = <String>{};
    for (final row in rawRows) {
      if (row['pilot']?.toString() == pilots[i] &&
          raceSet.contains(row['race']?.toString() ?? '')) {
        raceKeys.add(row['race']!.toString());
      }
    }
    starts[i] = raceKeys.length;
  }

  final attendance = List<double>.generate(
    pilots.length,
    (i) => (starts[i] / math.max(1, races.length)).clamp(0.0, 1.0).toDouble(),
  );

  final maxFuturePoints = remaining * 11;
  final futurePointHistograms = List<List<int>>.generate(
    pilots.length,
    (_) => List<int>.filled(maxFuturePoints + 1, 0),
  );
  final finalPointTotals = List<double>.filled(pilots.length, 0);
  final participationTotals = List<int>.filled(pilots.length, 0);
  final finalPositionTotals = List<double>.filled(pilots.length, 0);
  final top3Counts = List<int>.filled(pilots.length, 0);
  final titleShares = List<double>.filled(pilots.length, 0);
  final random = math.Random(_legacySeed(pilots, rawRows, simulations));

  for (var simulation = 0; simulation < simulations; simulation++) {
    final totals = List<double>.from(currentPoints);
    final futurePoints = List<double>.filled(pilots.length, 0);
    final participations = List<int>.filled(pilots.length, 0);

    for (var race = 0; race < remaining; race++) {
      for (var i = 0; i < pilots.length; i++) {
        final history = histories[i];
        if (history.isEmpty || random.nextDouble() >= attendance[i]) continue;
        final earned = history[random.nextInt(history.length)];
        totals[i] += earned;
        futurePoints[i] += earned;
        participations[i]++;
      }
    }

    final order = List<int>.generate(pilots.length, (index) => index)
      ..sort((a, b) {
        final byPoints = totals[b].compareTo(totals[a]);
        return byPoints != 0 ? byPoints : pilots[a].compareTo(pilots[b]);
      });

    final winningPoints = totals[order.first];
    final tiedWinners = order
        .where((index) => totals[index] == winningPoints)
        .toList();
    final winShare = 1.0 / tiedWinners.length;
    for (final winner in tiedWinners) {
      titleShares[winner] += winShare;
    }

    for (var positionIndex = 0; positionIndex < order.length; positionIndex++) {
      final pilot = order[positionIndex];
      final equalCount = order
          .where((other) => totals[other] == totals[pilot])
          .length;
      final pilotsAhead = order
          .where((other) => totals[other] > totals[pilot])
          .length;
      final rank = pilotsAhead + ((equalCount + 1) / 2);
      finalPointTotals[pilot] += totals[pilot];
      participationTotals[pilot] += participations[pilot];
      finalPositionTotals[pilot] += rank;
      if (rank <= 3) top3Counts[pilot]++;
      final bin = futurePoints[pilot].round().clamp(0, maxFuturePoints).toInt();
      futurePointHistograms[pilot][bin]++;
    }
  }

  final projections = <Map<String, Object?>>[];
  for (var i = 0; i < pilots.length; i++) {
    projections.add(<String, Object?>{
      'pilot': pilots[i],
      'currentPoints': currentPoints[i],
      'projectedPoints': finalPointTotals[i] / simulations,
      'titleProbability': (titleShares[i] / simulations) * 100,
      'expectedPosition': finalPositionTotals[i] / simulations,
      'expectedParticipation': participationTotals[i] / simulations,
      'attendanceProbability': attendance[i] * 100,
      'top3Probability': (top3Counts[i] / simulations) * 100,
      'futurePointsHistogram': futurePointHistograms[i],
    });
  }
  projections.sort((a, b) {
    final byProbability = (b['titleProbability'] as double).compareTo(
      a['titleProbability'] as double,
    );
    if (byProbability != 0) return byProbability;
    return (b['projectedPoints'] as double).compareTo(
      a['projectedPoints'] as double,
    );
  });

  return <String, Object?>{
    'simulations': simulations,
    'completedRaces': races.length,
    'remainingRaces': remaining,
    'totalRaces': totalRaces,
    'pilots': projections,
  };
}

int _legacySeed(
  List<String> pilots,
  List<Map<String, Object?>> rows,
  int simulations,
) {
  var hash = 0x345678;
  for (final character in pilots.join('|').codeUnits) {
    hash = ((hash * 31) + character) & 0x7fffffff;
  }
  for (final row in rows) {
    final text = '${row['pilot']}|${row['race']}|${row['points']}';
    for (final character in text.codeUnits) {
      hash = ((hash * 31) + character) & 0x7fffffff;
    }
  }
  return (hash ^ simulations) & 0x7fffffff;
}
