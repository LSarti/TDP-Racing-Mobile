import 'dart:math' as math;

/// Port do modelo de probabilidade de título usado no dashboard COPA TDP.
///
/// O formato da entrada e da saída é compatível com compute() / isolates:
/// somente mapas, listas, strings, números e booleanos são transferidos.
Map<String, Object?> runDashboardMonteCarlo(Map<String, Object?> input) {
  final races = List<String>.from(input['races'] as List);
  final pilots = List<String>.from(input['pilots'] as List)..sort();
  final totalRaces = (input['totalRaces'] as int?) ?? 10;
  final simulations = (input['simulations'] as int?) ?? 200000;
  final prior = (((input['prior'] as num?)?.toInt() ?? 3).clamp(1, 3)).toInt();
  final rawRows = (input['results'] as List)
      .map((value) => Map<String, Object?>.from(value as Map))
      .toList();

  if (pilots.isEmpty || rawRows.isEmpty || simulations <= 0) {
    return <String, Object?>{
      'pilots': <Map<String, Object?>>[],
      'simulations': simulations,
      'completedRaces': races.length,
      'remainingRaces': math.max(0, totalRaces - races.length).toInt(),
      'totalRaces': totalRaces,
      'prior': prior,
      'fieldMeanRel': 0.0,
      'fieldSDRel': 0.20,
      'blockSize': 1000,
      'stability': <Map<String, Object?>>[],
    };
  }

  final remaining = math.max(0, totalRaces - races.length).toInt();
  final raceIndex = <String, int>{
    for (var i = 0; i < races.length; i++) races[i]: i,
  };
  final recencyWeights = <String, double>{
    for (var i = 0; i < races.length; i++) races[i]: 1.0 + (i * 0.1),
  };

  final rows = <_SimulationRow>[];
  for (var i = 0; i < rawRows.length; i++) {
    final row = rawRows[i];
    final pilot = row['pilot']?.toString() ?? '';
    final race = row['race']?.toString() ?? '';
    if (!pilots.contains(pilot) || !raceIndex.containsKey(race)) continue;
    rows.add(
      _SimulationRow(
        originalIndex: i,
        pilot: pilot,
        race: race,
        position: (row['position'] as num?)?.toInt() ?? 99,
        points: (row['points'] as num?)?.toDouble() ?? 0,
        lapTimeMs: (row['lapTimeMs'] as num?)?.toInt(),
      ),
    );
  }

  if (rows.isEmpty) {
    return <String, Object?>{
      'pilots': <Map<String, Object?>>[],
      'simulations': simulations,
      'completedRaces': races.length,
      'remainingRaces': remaining,
      'totalRaces': totalRaces,
      'prior': prior,
      'fieldMeanRel': 0.0,
      'fieldSDRel': 0.20,
      'blockSize': 1000,
      'stability': <Map<String, Object?>>[],
    };
  }

  // Tamanho real do grid em cada etapa.
  final fieldSizeByRace = <String, int>{};
  for (final race in races) {
    fieldSizeByRace[race] = rows
        .where((row) => row.race == race)
        .map((row) => row.pilot)
        .toSet()
        .length;
  }

  double relativePerformance(int position, int fieldSize) {
    if (position <= 0) return double.nan;
    if (fieldSize <= 1) return 1;
    return _clamp(1 - ((position - 1) / (fieldSize - 1)), 0, 1);
  }

  final pilotRows = <String, List<_SimulationRow>>{
    for (final pilot in pilots) pilot: <_SimulationRow>[],
  };
  for (final row in rows) {
    pilotRows[row.pilot]!.add(row);
  }

  // A pontuação atual inclui +1 ponto para a melhor volta de cada etapa,
  // exatamente como no dashboard.
  final bestLapRowsByRace = <String, List<_SimulationRow>>{};
  final historicalBestLapWinnerByRace = <String, String>{};
  for (final race in races) {
    final raceLapRows = rows
        .where((row) => row.race == race && row.lapTimeMs != null)
        .toList();

    // O dashboard usa ordenação estável por tempo para atribuir o ponto
    // histórico; em empate, vence a primeira linha original do arquivo.
    final historicalOrder = List<_SimulationRow>.from(raceLapRows)
      ..sort((a, b) {
        final byTime = a.lapTimeMs!.compareTo(b.lapTimeMs!);
        return byTime != 0
            ? byTime
            : a.originalIndex.compareTo(b.originalIndex);
      });
    if (historicalOrder.isNotEmpty) {
      historicalBestLapWinnerByRace[race] = historicalOrder.first.pilot;
    }

    // Na estatística de ritmo de volta do dashboard, empates de tempo são
    // ordenados alfabeticamente pelo nome do piloto.
    bestLapRowsByRace[race] = List<_SimulationRow>.from(raceLapRows)
      ..sort((a, b) {
        final byTime = a.lapTimeMs!.compareTo(b.lapTimeMs!);
        return byTime != 0
            ? byTime
            : a.pilot.toUpperCase().compareTo(b.pilot.toUpperCase());
      });
  }

  final currentPoints = List<double>.filled(pilots.length, 0);
  final historicalRaceCount = List<int>.filled(pilots.length, 0);
  final observationWeight = List<double>.filled(pilots.length, 0);
  final rawMean = List<double>.filled(pilots.length, 0);
  final rawSD = List<double>.filled(pilots.length, 0);
  final meanRel = List<double>.filled(pilots.length, 0);
  final sdRel = List<double>.filled(pilots.length, 0);
  final participation = List<double>.filled(pilots.length, 0);
  final lapMeanRel = List<double>.filled(pilots.length, 0);
  final lapSdRel = List<double>.filled(pilots.length, 0);
  final lapTimeMean = List<double>.filled(pilots.length, 0);
  final lapTimeSD = List<double>.filled(pilots.length, 0);
  final lapRankMean = List<double>.filled(pilots.length, 0);
  final lapRankSD = List<double>.filled(pilots.length, 0);
  final bestLapRate = List<double>.filled(pilots.length, 0);
  final lapConsistency = List<double>.filled(pilots.length, 0);
  final lapConsistencyScore = List<double>.filled(pilots.length, 0);
  final lapObservationWeight = List<double>.filled(pilots.length, 0);
  final historicalBestLapWins = List<int>.filled(pilots.length, 0);

  // Estatísticas gerais do grid para o prior e para pilotos com pouco histórico.
  final allPerformanceValues = <double>[];
  final allPerformanceWeights = <double>[];
  for (final row in rows) {
    final value = relativePerformance(
      row.position,
      fieldSizeByRace[row.race] ?? 1,
    );
    if (value.isFinite) {
      allPerformanceValues.add(value);
      allPerformanceWeights.add(recencyWeights[row.race] ?? 1);
    }
  }
  final fieldMeanRel = _weightedMean(
    allPerformanceValues,
    allPerformanceWeights,
  );
  final fieldSDRel =
      _weightedSd(allPerformanceValues, allPerformanceWeights) == 0
      ? 0.20
      : _weightedSd(allPerformanceValues, allPerformanceWeights);

  // Estatísticas gerais de melhor volta, normalizadas dentro de cada etapa.
  final lapPairTimeScores = <double>[];
  final lapPairRankScores = <double>[];
  final lapPairBestRates = <double>[];
  final lapPairWeights = <double>[];
  for (final race in races) {
    final lapRows = bestLapRowsByRace[race] ?? <_SimulationRow>[];
    if (lapRows.isEmpty) continue;
    final times = lapRows.map((row) => row.lapTimeMs!).toList();
    final minTime = times.reduce((a, b) => a < b ? a : b);
    final maxTime = times.reduce((a, b) => a > b ? a : b);
    final weight = recencyWeights[race] ?? 1;
    for (var i = 0; i < lapRows.length; i++) {
      final denominator = maxTime - minTime;
      final timeScore = denominator > 0
          ? _clamp(1 - ((times[i] - minTime) / denominator), 0, 1)
          : 0.5;
      final rankScore = relativePerformance(i + 1, lapRows.length);
      if (timeScore.isFinite && rankScore.isFinite) {
        lapPairTimeScores.add(timeScore);
        lapPairRankScores.add(rankScore);
        lapPairBestRates.add(i == 0 ? 1 : 0);
        lapPairWeights.add(weight);
      }
    }
  }

  final fieldMeanLapTime = lapPairTimeScores.isNotEmpty
      ? _weightedMean(lapPairTimeScores, lapPairWeights)
      : 0.92;
  final weightedLapTimeSd = lapPairTimeScores.isNotEmpty
      ? _weightedSd(lapPairTimeScores, lapPairWeights)
      : 0.06;
  final fieldSDLapTime = weightedLapTimeSd == 0 ? 0.06 : weightedLapTimeSd;
  final fieldMeanLapRank = lapPairRankScores.isNotEmpty
      ? _weightedMean(lapPairRankScores, lapPairWeights)
      : 0.5;
  final weightedLapRankSd = lapPairRankScores.isNotEmpty
      ? _weightedSd(lapPairRankScores, lapPairWeights)
      : 0.20;
  final fieldSDLapRank = weightedLapRankSd == 0 ? 0.20 : weightedLapRankSd;
  final totalLapWeight = lapPairWeights.fold<double>(
    0,
    (sum, value) => sum + value,
  );
  final totalBestWeight = races.fold<double>(
    0,
    (sum, race) =>
        sum +
        ((bestLapRowsByRace[race]?.isNotEmpty ?? false)
            ? (recencyWeights[race] ?? 1)
            : 0),
  );
  final fieldBestLapRate = totalBestWeight / math.max(1, totalLapWeight);
  final fieldLapConsistencyScore = _clamp(1 - (fieldSDLapTime / 0.35), 0, 1);
  final fieldMeanLapRel =
      0.75 * fieldMeanLapTime +
      0.15 * fieldBestLapRate +
      0.10 * fieldLapConsistencyScore;
  final fieldSDLapRel = math
      .max(0.05, (0.70 * fieldSDLapTime) + (0.30 * fieldSDLapRank))
      .toDouble();

  for (var i = 0; i < pilots.length; i++) {
    final pilot = pilots[i];
    final history = pilotRows[pilot]!;
    final performanceValues = <double>[];
    final performanceWeights = <double>[];
    for (final row in history) {
      final value = relativePerformance(
        row.position,
        fieldSizeByRace[row.race] ?? 1,
      );
      if (value.isFinite) {
        performanceValues.add(value);
        performanceWeights.add(recencyWeights[row.race] ?? 1);
      }
    }

    final weightsTotal = performanceWeights.fold<double>(
      0,
      (sum, value) => sum + value,
    );
    final pilotRawMean = weightsTotal > 0
        ? _weightedMean(performanceValues, performanceWeights)
        : fieldMeanRel;
    final pilotRawSD = performanceValues.length >= 2
        ? _weightedSd(performanceValues, performanceWeights)
        : fieldSDRel;

    // Histórico individual de melhor volta.
    final pilotLapTimeScores = <double>[];
    final pilotLapRankScores = <double>[];
    final pilotLapBestRates = <double>[];
    final pilotLapWeights = <double>[];
    for (final row in history) {
      final lapRows = bestLapRowsByRace[row.race] ?? <_SimulationRow>[];
      if (lapRows.isEmpty || row.lapTimeMs == null) continue;
      final rankIndex = lapRows.indexWhere(
        (candidate) => identical(candidate, row),
      );
      if (rankIndex < 0) continue;
      final fastest = lapRows.first.lapTimeMs!;
      final timeScore = _clamp(fastest / row.lapTimeMs!, 0, 1);
      final rankScore = relativePerformance(rankIndex + 1, lapRows.length);
      if (timeScore.isFinite && rankScore.isFinite) {
        pilotLapTimeScores.add(timeScore);
        pilotLapRankScores.add(rankScore);
        pilotLapBestRates.add(rankIndex == 0 ? 1 : 0);
        pilotLapWeights.add(recencyWeights[row.race] ?? 1);
      }
    }

    final lapWeight = pilotLapWeights.fold<double>(
      0,
      (sum, value) => sum + value,
    );
    final pilotRawLapTimeMean = lapWeight > 0
        ? _weightedMean(pilotLapTimeScores, pilotLapWeights)
        : fieldMeanLapTime;
    final pilotRawLapTimeSD = pilotLapTimeScores.length >= 2
        ? _weightedSd(pilotLapTimeScores, pilotLapWeights)
        : fieldSDLapTime;
    final pilotRawLapRankMean = lapWeight > 0
        ? _weightedMean(pilotLapRankScores, pilotLapWeights)
        : fieldMeanLapRank;
    final pilotRawLapRankSD = pilotLapRankScores.length >= 2
        ? _weightedSd(pilotLapRankScores, pilotLapWeights)
        : fieldSDLapRank;
    final pilotRawBestLapRate = lapWeight > 0
        ? _weightedMean(pilotLapBestRates, pilotLapWeights)
        : fieldBestLapRate;
    final pilotRawLapConsistencyScore = _clamp(
      1 - (pilotRawLapTimeSD / 0.35),
      0,
      1,
    );

    final raceKeys = history.map((row) => row.race).toSet();
    historicalRaceCount[i] = raceKeys.length;
    final bestLapWins = history
        .where((row) => historicalBestLapWinnerByRace[row.race] == row.pilot)
        .length;
    historicalBestLapWins[i] = bestLapWins;
    currentPoints[i] = history.fold<double>(0, (sum, row) {
      final bonus = historicalBestLapWinnerByRace[row.race] == row.pilot
          ? 1.0
          : 0.0;
      return sum + row.points + bonus;
    });

    observationWeight[i] = weightsTotal;
    rawMean[i] = pilotRawMean;
    rawSD[i] = pilotRawSD;
    meanRel[i] =
        ((weightsTotal * pilotRawMean) + (prior * fieldMeanRel)) /
        (weightsTotal + prior);
    sdRel[i] =
        ((weightsTotal * pilotRawSD) + (prior * fieldSDRel)) /
        (weightsTotal + prior);

    // Regra de participação histórica do dashboard, incluindo Berton = 80%.
    participation[i] = pilot.toUpperCase() == 'BERTON'
        ? 0.8
        : (races.isNotEmpty ? raceKeys.length / races.length : 0.0);

    lapObservationWeight[i] = lapWeight;
    lapTimeMean[i] =
        ((lapWeight * pilotRawLapTimeMean) + (prior * fieldMeanLapTime)) /
        (lapWeight + prior);
    lapTimeSD[i] = math
        .max(
          0.02,
          ((lapWeight * pilotRawLapTimeSD) + (prior * fieldSDLapTime)) /
              (lapWeight + prior),
        )
        .toDouble();
    lapRankMean[i] =
        ((lapWeight * pilotRawLapRankMean) + (prior * fieldMeanLapRank)) /
        (lapWeight + prior);
    lapRankSD[i] = math
        .max(
          0.03,
          ((lapWeight * pilotRawLapRankSD) + (prior * fieldSDLapRank)) /
              (lapWeight + prior),
        )
        .toDouble();
    bestLapRate[i] =
        ((lapWeight * pilotRawBestLapRate) + (prior * fieldBestLapRate)) /
        (lapWeight + prior);
    lapConsistencyScore[i] =
        ((lapWeight * pilotRawLapConsistencyScore) +
            (prior * fieldLapConsistencyScore)) /
        (lapWeight + prior);
    lapMeanRel[i] =
        ((lapWeight *
                ((0.75 * pilotRawLapTimeMean) +
                    (0.15 * pilotRawBestLapRate) +
                    (0.10 * pilotRawLapConsistencyScore))) +
            (prior * fieldMeanLapRel)) /
        (lapWeight + prior);
    lapSdRel[i] = math
        .max(
          0.04,
          ((lapWeight *
                      ((0.70 * pilotRawLapTimeSD) +
                          (0.30 * pilotRawLapRankSD))) +
                  (prior * fieldSDLapRel)) /
              (lapWeight + prior),
        )
        .toDouble();
    lapConsistency[i] = _clamp(
      ((lapWeight * pilotRawLapConsistencyScore) +
              (prior * fieldLapConsistencyScore)) /
          (lapWeight + prior) *
          100,
      0,
      100,
    );
  }

  final random = _DashboardRandom(_makeSeed(pilots, prior));
  final pilotCount = pilots.length;
  final maxFuture = remaining * 11;
  final futureTotals = List<double>.filled(pilotCount, 0);
  final participationTotals = List<int>.filled(pilotCount, 0);
  final finalPositionTotals = List<double>.filled(pilotCount, 0);
  final top3Counts = List<int>.filled(pilotCount, 0);
  final wins = List<double>.filled(pilotCount, 0);
  final bestLapTotals = List<double>.filled(pilotCount, 0);
  final bestLapAnyCounts = List<int>.filled(pilotCount, 0);
  final pointHist = List<List<int>>.generate(
    pilotCount,
    (_) => List<int>.filled(maxFuture + 1, 0),
  );
  final positionHist = List<List<int>>.generate(
    pilotCount,
    (_) => List<int>.filled(pilotCount + 1, 0),
  );
  final participationHist = List<List<int>>.generate(
    pilotCount,
    (_) => List<int>.filled(remaining + 1, 0),
  );
  final bestLapHist = List<List<int>>.generate(
    pilotCount,
    (_) => List<int>.filled(remaining + 1, 0),
  );

  const blockSize = 1000;
  final blockCount = (simulations / blockSize).ceil();
  final blockWins = List<List<double>>.generate(
    blockCount,
    (_) => List<double>.filled(pilotCount, 0),
  );

  final finalPoints = List<double>.filled(pilotCount, 0);
  final latent = List<double>.filled(pilotCount, 0);
  final lapLatent = List<double>.filled(pilotCount, 0);
  final participationCounts = List<int>.filled(pilotCount, 0);
  final bestLapWonThisSimulation = List<bool>.filled(pilotCount, false);
  final lapWinsThisSimulation = List<int>.filled(pilotCount, 0);

  for (var simulation = 0; simulation < simulations; simulation++) {
    for (var i = 0; i < pilotCount; i++) {
      finalPoints[i] = currentPoints[i];
      participationCounts[i] = 0;
      bestLapWonThisSimulation[i] = false;
      lapWinsThisSimulation[i] = 0;
    }

    for (var race = 0; race < remaining; race++) {
      final raceOrder = <int>[];
      for (var i = 0; i < pilotCount; i++) {
        if (random.nextDouble() < participation[i]) {
          latent[i] = _clamp(
            meanRel[i] + (sdRel[i] * random.nextNormal()),
            0,
            1,
          );
          raceOrder.add(i);
          participationCounts[i]++;
          participationTotals[i]++;
        }
      }

      raceOrder.sort((a, b) {
        final byPerformance = latent[b].compareTo(latent[a]);
        return byPerformance != 0 ? byPerformance : a.compareTo(b);
      });

      for (var position = 0; position < raceOrder.length; position++) {
        final index = raceOrder[position];
        final points = _pointsForPosition(position + 1).toDouble();
        finalPoints[index] += points;
        futureTotals[index] += points;
      }

      // Melhor volta como dimensão própria, com correlação moderada de 25%
      // com o desempenho da corrida. Uma melhor volta vale +1 ponto.
      const raceLapCorrelation = 0.25;
      var lapWinner = -1;
      var lapBest = double.negativeInfinity;
      for (final index in raceOrder) {
        final consistencyFactor = _clamp(
          1 - (lapConsistency[index] / 220),
          0.55,
          1,
        );
        final baseSigma = math
            .max(0.025, lapSdRel[index] * consistencyFactor)
            .toDouble();
        final raceSigma = math
            .max(0.02, lapSdRel[index] * raceLapCorrelation)
            .toDouble();
        final raceSd = math.max(0.06, sdRel[index]).toDouble();
        final raceZ = _clamp(
          (latent[index] - meanRel[index]) / raceSd,
          -2.5,
          2.5,
        );
        final ownSigma =
            baseSigma *
            math.sqrt(
              math.max(0.05, 1 - (raceLapCorrelation * raceLapCorrelation)),
            );
        lapLatent[index] = _clamp(
          lapMeanRel[index] +
              (ownSigma * random.nextNormal()) +
              (raceSigma * raceZ),
          0,
          1,
        );
        if (lapLatent[index] > lapBest ||
            (lapLatent[index] == lapBest && index < lapWinner)) {
          lapBest = lapLatent[index];
          lapWinner = index;
        }
      }

      if (lapWinner >= 0) {
        finalPoints[lapWinner] += 1;
        futureTotals[lapWinner] += 1;
        bestLapTotals[lapWinner] += 1;
        lapWinsThisSimulation[lapWinner]++;
        bestLapWonThisSimulation[lapWinner] = true;
      }
    }

    for (var i = 0; i < pilotCount; i++) {
      if (bestLapWonThisSimulation[i]) bestLapAnyCounts[i]++;
      bestLapHist[i][lapWinsThisSimulation[i]]++;
    }

    final order = List<int>.generate(pilotCount, (index) => index);
    order.sort((a, b) {
      final byPoints = finalPoints[b].compareTo(finalPoints[a]);
      return byPoints != 0 ? byPoints : a.compareTo(b);
    });

    final block = simulation ~/ blockSize;
    for (var i = 0; i < pilotCount; i++) {
      final futurePoints = _clamp(
        finalPoints[i] - currentPoints[i],
        0,
        maxFuture.toDouble(),
      ).round();
      pointHist[i][futurePoints]++;
      participationHist[i][participationCounts[i]]++;
    }
    for (var position = 0; position < pilotCount; position++) {
      positionHist[order[position]][position + 1]++;
    }

    final bestScore = finalPoints[order.first];
    var tieCount = 1;
    while (tieCount < pilotCount && finalPoints[order[tieCount]] == bestScore) {
      tieCount++;
    }
    final winShare = 1 / tieCount;
    for (var i = 0; i < tieCount; i++) {
      wins[order[i]] += winShare;
      blockWins[block][order[i]] += winShare;
    }

    final topCount = math.min(3, pilotCount).toInt();
    for (var i = 0; i < topCount; i++) {
      top3Counts[order[i]]++;
    }

    var start = 0;
    while (start < pilotCount) {
      var end = start + 1;
      while (end < pilotCount &&
          finalPoints[order[end]] == finalPoints[order[start]]) {
        end++;
      }
      final averageRank = ((start + 1) + end) / 2;
      for (var i = start; i < end; i++) {
        finalPositionTotals[order[i]] += averageRank;
      }
      start = end;
    }
  }

  final projections = <Map<String, Object?>>[];
  for (var i = 0; i < pilotCount; i++) {
    final probability = wins[i] / simulations;
    const z = 1.96;
    final denominator = 1 + ((z * z) / simulations);
    final center = (probability + ((z * z) / (2 * simulations))) / denominator;
    final half =
        z *
        math.sqrt(
          ((probability * (1 - probability)) / simulations) +
              ((z * z) / (4 * simulations * simulations)),
        ) /
        denominator;

    projections.add(<String, Object?>{
      'pilot': pilots[i],
      'currentPoints': currentPoints[i],
      'projectedPoints': currentPoints[i] + (futureTotals[i] / simulations),
      'futurePoints': futureTotals[i] / simulations,
      'titleProbability': probability * 100,
      'mcLow': math.max(0, (center - half) * 100),
      'mcHigh': math.min(100, (center + half) * 100),
      'mcUncertainty': half * 100,
      'expectedParticipation': participationTotals[i] / simulations,
      'expectedFinalPosition': finalPositionTotals[i] / simulations,
      'expectedBestLaps': bestLapTotals[i] / simulations,
      'bestLapChance': remaining > 0
          ? (bestLapTotals[i] / simulations / remaining) * 100
          : 0,
      'bestLapAnyRate': (bestLapAnyCounts[i] / simulations) * 100,
      'top3Probability': (top3Counts[i] / simulations) * 100,
      'meanRelativePerformance': meanRel[i],
      'sdRelativePerformance': sdRel[i],
      'lapMeanRelative': lapMeanRel[i],
      'lapSdRelative': lapSdRel[i],
      'lapTimeMean': lapTimeMean[i],
      'lapTimeSD': lapTimeSD[i],
      'lapRankMean': lapRankMean[i],
      'lapRankSD': lapRankSD[i],
      'bestLapRate': bestLapRate[i],
      'lapConsistency': lapConsistency[i],
      'participationRate': participation[i],
      'historicalRaces': historicalRaceCount[i],
      'observationWeight': observationWeight[i],
      'rawMean': rawMean[i],
      'rawSD': rawSD[i],
      'lapObservationWeight': lapObservationWeight[i],
      'historicalBestLapWins': historicalBestLapWins[i],
      'pointsHistogram': pointHist[i],
      'positionHistogram': positionHist[i],
      'participationHistogram': participationHist[i],
      'bestLapHistogram': bestLapHist[i],
    });
  }

  projections.sort((a, b) {
    final byProbability = (b['titleProbability'] as double).compareTo(
      a['titleProbability'] as double,
    );
    if (byProbability != 0) return byProbability;
    final byProjectedPoints = (b['projectedPoints'] as double).compareTo(
      a['projectedPoints'] as double,
    );
    if (byProjectedPoints != 0) return byProjectedPoints;
    return (a['pilot'] as String).compareTo(b['pilot'] as String);
  });

  var cumulativeWins = List<double>.filled(pilotCount, 0);
  final stability = <Map<String, Object?>>[];
  for (var block = 0; block < blockCount; block++) {
    for (var i = 0; i < pilotCount; i++) {
      cumulativeWins[i] += blockWins[block][i];
    }
    final evaluated = math.min(simulations, (block + 1) * blockSize).toInt();
    stability.add(<String, Object?>{
      'simulations': evaluated,
      'probabilities': <String, double>{
        for (var i = 0; i < pilotCount; i++)
          pilots[i]: cumulativeWins[i] / evaluated * 100,
      },
    });
  }

  return <String, Object?>{
    'pilots': projections,
    'simulations': simulations,
    'completedRaces': races.length,
    'remainingRaces': remaining,
    'totalRaces': totalRaces,
    'prior': prior,
    'fieldMeanRel': fieldMeanRel,
    'fieldSDRel': fieldSDRel,
    'blockSize': blockSize,
    'stability': stability,
  };
}

class _SimulationRow {
  const _SimulationRow({
    required this.originalIndex,
    required this.pilot,
    required this.race,
    required this.position,
    required this.points,
    required this.lapTimeMs,
  });

  final int originalIndex;
  final String pilot;
  final String race;
  final int position;
  final double points;
  final int? lapTimeMs;
}

class _DashboardRandom {
  _DashboardRandom(int seed) : _state = seed & 0xffffffff;

  int _state;

  double nextDouble() {
    _state = ((_state * 1664525) + 1013904223) & 0xffffffff;
    return _state / 4294967296.0;
  }

  double nextNormal() {
    var u = 0.0;
    var v = 0.0;
    while (u == 0) {
      u = nextDouble();
    }
    while (v == 0) {
      v = nextDouble();
    }
    return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * v);
  }
}

double _weightedMean(List<double> values, List<double> weights) {
  var sumWeights = 0.0;
  var weightedSum = 0.0;
  for (var i = 0; i < values.length; i++) {
    final weight = weights[i];
    final value = values[i];
    if (value.isFinite && weight > 0) {
      sumWeights += weight;
      weightedSum += weight * value;
    }
  }
  return sumWeights > 0 ? weightedSum / sumWeights : 0;
}

double _weightedSd(List<double> values, List<double> weights) {
  final mean = _weightedMean(values, weights);
  var sumWeights = 0.0;
  var sumSquared = 0.0;
  for (var i = 0; i < values.length; i++) {
    final weight = weights[i];
    final value = values[i];
    if (value.isFinite && weight > 0) {
      sumWeights += weight;
      final difference = value - mean;
      sumSquared += weight * difference * difference;
    }
  }
  return sumWeights > 0 ? math.sqrt(sumSquared / sumWeights) : 0;
}

double _clamp(double value, double lower, double upper) =>
    value < lower ? lower : (value > upper ? upper : value);

int _pointsForPosition(int position) {
  switch (position) {
    case 1:
      return 10;
    case 2:
      return 7;
    case 3:
      return 5;
    case 4:
      return 3;
    case 5:
      return 2;
    case 6:
      return 1;
    default:
      return 0;
  }
}

int _makeSeed(List<String> pilots, int prior) {
  var seed = (20260920 + (prior * 1000)) & 0xffffffff;
  final sortedPilots = List<String>.from(pilots)..sort();
  for (final pilot in sortedPilots) {
    for (var i = 0; i < pilot.length; i++) {
      seed = (seed + (pilot.codeUnitAt(i) * (i + 3))) & 0xffffffff;
    }
  }
  return seed;
}
