import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/domain/championship_simulation.dart';
import 'package:tdp_racing_next/domain/legacy_championship_simulation.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

Map<String, Object?> _forecastWorker(Map<String, Object?> input) =>
    runDashboardMonteCarlo(input);

Map<String, Object?> _legacyForecastWorker(Map<String, Object?> input) =>
    runLegacyBootstrapSimulation(input);

class ForecastPage extends ConsumerStatefulWidget {
  const ForecastPage({super.key});

  @override
  ConsumerState<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends ConsumerState<ForecastPage> {
  static const int _totalRaces = 10;
  static const int _simulations = 200000;
  static const int _legacySimulations = 20000;

  int _prior = 3;
  bool _running = false;
  _ForecastRun? _result;
  String? _selectedPilot;
  bool _legacyRunning = false;
  String _simulationMode = 'new';
  _LegacyForecastRun? _legacyResult;
  String? _legacySelectedPilot;

  Future<void> _runForecast(AppSnapshot snapshot) async {
    if (snapshot.standings.isEmpty || snapshot.races.isEmpty) return;
    setState(() {
      _running = true;
      _result = null;
    });

    try {
      final standings = snapshot.standings.toList()
        ..sort((a, b) => a.driver.name.compareTo(b.driver.name));
      final pilots = standings.map((standing) => standing.driver.name).toList();
      final allowedPilots = pilots.toSet();
      final rows = <Map<String, Object?>>[];

      // Preserva a ordem original dos registros do SQLite para desempates
      // históricos de volta mais rápida, como no sort estável do dashboard.
      for (final row in snapshot.results) {
        final driver = snapshot.driverById(row.driverId);
        final race = snapshot.raceById(row.raceId);
        if (driver == null ||
            race == null ||
            !allowedPilots.contains(driver.name)) {
          continue;
        }
        rows.add(<String, Object?>{
          'pilot': driver.name,
          'race': race.name,
          'position': row.position,
          'points': row.points,
          'lapTimeMs': row.bestLapMs,
        });
      }

      final input = <String, Object?>{
        'pilots': pilots,
        'races': snapshot.races.map((race) => race.name).toList(),
        'results': rows,
        'totalRaces': _totalRaces,
        'simulations': _simulations,
        'prior': _prior,
      };
      final raw = await compute(_forecastWorker, input);
      if (!mounted) return;
      final parsed = _ForecastRun.fromMap(raw);
      setState(() {
        _result = parsed;
        _selectedPilot = parsed.projections.isNotEmpty
            ? parsed.projections.first.pilot
            : null;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível executar a simulação: $error'),
        ),
      );
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _runLegacyForecast(AppSnapshot snapshot) async {
    if (snapshot.standings.isEmpty || snapshot.races.isEmpty) return;
    setState(() {
      _legacyRunning = true;
      _legacyResult = null;
    });

    try {
      final standings = snapshot.standings.toList()
        ..sort((a, b) => a.driver.name.compareTo(b.driver.name));
      final pilots = standings.map((standing) => standing.driver.name).toList();
      final allowedPilots = pilots.toSet();
      final rows = <Map<String, Object?>>[];

      for (final row in snapshot.results) {
        final driver = snapshot.driverById(row.driverId);
        final race = snapshot.raceById(row.raceId);
        if (driver == null ||
            race == null ||
            !allowedPilots.contains(driver.name)) {
          continue;
        }
        rows.add(<String, Object?>{
          'pilot': driver.name,
          'race': race.name,
          'points': snapshot.pointsForResult(row),
        });
      }

      final raw = await compute(_legacyForecastWorker, <String, Object?>{
        'pilots': pilots,
        'races': snapshot.races.map((race) => race.name).toList(),
        'results': rows,
        'totalRaces': _totalRaces,
        'simulations': _legacySimulations,
      });
      if (!mounted) return;
      final parsed = _LegacyForecastRun.fromMap(raw);
      setState(() {
        _legacyResult = parsed;
        _legacySelectedPilot = parsed.projections.isNotEmpty
            ? parsed.projections.first.pilot
            : null;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível executar a simulação clássica: $error',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _legacyRunning = false);
    }
  }

  Widget _buildLegacySimulation(AppSnapshot snapshot) {
    final result = _legacyResult;
    final projections = result?.projections ?? const <_LegacyProjection>[];
    final selected = projections.isEmpty
        ? null
        : projections.firstWhere(
            (item) => item.pilot == _legacySelectedPilot,
            orElse: () => projections.first,
          );
    final completed = snapshot.races.length;
    final remaining = math.max(0, _totalRaces - completed).toInt();

    final settings = TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('MODELO CLÁSSICO • BOOTSTRAP HISTÓRICO'),
          const SizedBox(height: 12),
          _InfoPair(
            label: 'Etapas registradas',
            value: '$completed / $_totalRaces',
          ),
          const SizedBox(height: 7),
          _InfoPair(label: 'Corridas restantes', value: '$remaining'),
          const SizedBox(height: 7),
          const _InfoPair(label: 'Simulações por execução', value: '20.000'),
          const Divider(height: 24),
          const Text(
            'Como funciona',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          const Text(
            'Para cada etapa futura, o modelo sorteia um resultado do histórico daquele piloto, com reposição. A presença é estimada pela frequência com que ele participou das etapas anteriores.',
            style: TextStyle(color: TdpColors.muted, fontSize: 10, height: 1.5),
          ),
          const SizedBox(height: 12),
          const _InfoPair(label: 'Média e desvio-padrão', value: 'Não usados'),
          const SizedBox(height: 6),
          const _InfoPair(label: 'Recência / Prior', value: 'Não aplicados'),
          const SizedBox(height: 6),
          const _InfoPair(
            label: 'Melhor volta',
            value: 'Ponto histórico +1 incorporado',
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed:
                  _legacyRunning ||
                      snapshot.standings.isEmpty ||
                      snapshot.races.isEmpty
                  ? null
                  : () => _runLegacyForecast(snapshot),
              icon: _legacyRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: TdpColors.background,
                      ),
                    )
                  : const Icon(Icons.replay_rounded),
              label: Text(
                _legacyRunning
                    ? 'Simulando 20.000 campeonatos...'
                    : 'Executar simulação clássica',
              ),
            ),
          ),
          if (_legacyRunning) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 3),
            const SizedBox(height: 6),
            const Text(
              'O cálculo é executado em isolate para não bloquear a interface.',
              style: TextStyle(color: TdpColors.muted, fontSize: 10),
            ),
          ],
        ],
      ),
    );

    final results = TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('CHANCES ESTIMADAS DE TÍTULO'),
          const SizedBox(height: 12),
          if (result == null && !_legacyRunning)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 34),
              child: Center(
                child: Text(
                  'Execute a simulação clássica para visualizar as probabilidades.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TdpColors.muted, fontSize: 12),
                ),
              ),
            )
          else ...[
            if (projections.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: TdpColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: TdpColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: TdpColors.amber,
                      size: 27,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'FAVORITO DO MODELO CLÁSSICO',
                            style: TextStyle(
                              color: TdpColors.muted,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            projections.first.pilot,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${projections.first.titleProbability.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: TdpColors.amber,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${result!.completedRaces}/${result.totalRaces} etapas registradas • ${result.remainingRaces} restantes • ${result.simulations} simulações.',
                style: const TextStyle(color: TdpColors.muted, fontSize: 10),
              ),
              const SizedBox(height: 15),
              ...projections.map((projection) {
                final probability = (projection.titleProbability / 100)
                    .clamp(0.0, 1.0)
                    .toDouble();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              projection.pilot,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '${projection.titleProbability.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: TdpColors.amber,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: probability,
                          minHeight: 8,
                          backgroundColor: TdpColors.surfaceRaised,
                          color: TdpColors.amber,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 1000;
            return stacked
                ? Column(
                    children: [settings, const SizedBox(height: 14), results],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: settings),
                      const SizedBox(width: 16),
                      Expanded(flex: 6, child: results),
                    ],
                  );
          },
        ),
        if (selected != null) ...[
          const SizedBox(height: 16),
          _buildLegacyProjectionTable(projections),
          const SizedBox(height: 16),
          _buildLegacyPilotDetails(selected, projections),
        ],
      ],
    );
  }

  Widget _buildLegacyProjectionTable(List<_LegacyProjection> projections) {
    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('PROJEÇÃO POR PILOTO • MODELO CLÁSSICO'),
          const SizedBox(height: 11),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 22,
              columns: const [
                DataColumn(label: Text('PILOTO')),
                DataColumn(label: Text('CHANCE DE TÍTULO')),
                DataColumn(label: Text('PONTOS PROJETADOS')),
                DataColumn(label: Text('POSIÇÃO MÉDIA')),
                DataColumn(label: Text('PRESENÇAS FUTURAS')),
              ],
              rows: projections
                  .map(
                    (projection) => DataRow(
                      selected: projection.pilot == _legacySelectedPilot,
                      onSelectChanged: (_) => setState(
                        () => _legacySelectedPilot = projection.pilot,
                      ),
                      cells: [
                        DataCell(Text(projection.pilot)),
                        DataCell(
                          Text(
                            '${projection.titleProbability.toStringAsFixed(1)}%',
                          ),
                        ),
                        DataCell(
                          Text(projection.projectedPoints.toStringAsFixed(1)),
                        ),
                        DataCell(
                          Text(projection.expectedPosition.toStringAsFixed(2)),
                        ),
                        DataCell(
                          Text(
                            projection.expectedParticipation.toStringAsFixed(2),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegacyPilotDetails(
    _LegacyProjection projection,
    List<_LegacyProjection> allProjections,
  ) {
    final histogram = projection.futurePointsHistogram;
    final percentiles = [
      ('P10', projection.percentile(0.10)),
      ('P25', projection.percentile(0.25)),
      ('Mediana', projection.percentile(0.50)),
      ('P75', projection.percentile(0.75)),
      ('P90', projection.percentile(0.90)),
    ];
    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('DISTRIBUIÇÃO INDIVIDUAL • MODELO CLÁSSICO'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: projection.pilot,
                  decoration: const InputDecoration(
                    labelText: 'Piloto analisado',
                  ),
                  items: allProjections
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.pilot,
                          child: Text(item.pilot),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _legacySelectedPilot = value),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'CHANCE DE TÍTULO',
                    style: TextStyle(
                      color: TdpColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${projection.titleProbability.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: TdpColors.amber,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricPill(
                label: 'Pontos atuais',
                value: projection.currentPoints.toStringAsFixed(1),
              ),
              _MetricPill(
                label: 'Pontos projetados',
                value: projection.projectedPoints.toStringAsFixed(1),
              ),
              _MetricPill(
                label: 'Posição média',
                value: projection.expectedPosition.toStringAsFixed(2),
              ),
              _MetricPill(
                label: 'Top 3',
                value: '${projection.top3Probability.toStringAsFixed(1)}%',
              ),
              _MetricPill(
                label: 'Presença futura',
                value:
                    '${projection.attendanceProbability.toStringAsFixed(1)}%',
              ),
              _MetricPill(
                label: 'Participações',
                value: projection.expectedParticipation.toStringAsFixed(2),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'PONTOS ADICIONAIS — PERCENTIS',
            style: TextStyle(
              color: TdpColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: percentiles
                .map(
                  (item) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 5),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: TdpColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Column(
                        children: [
                          Text(
                            item.$1,
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.$2.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          _HistogramChart(
            title: 'Distribuição dos pontos adicionais nas corridas restantes',
            values: histogram,
            labels: List.generate(histogram.length, (index) => '$index'),
            color: TdpColors.amber,
          ),
          const SizedBox(height: 10),
          const Text(
            'Este é o modelo clássico do aplicativo: reamostra o desempenho histórico individual. Ele é mantido para comparação e não usa as premissas estatísticas da nova simulação.',
            style: TextStyle(color: TdpColors.muted, fontSize: 9, height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(appSnapshotProvider);
    return snapshotAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Erro ao carregar simulação: $error')),
      data: (snapshot) {
        final completed = snapshot.races.length;
        final remaining = math.max(0, _totalRaces - completed).toInt();
        final projections =
            _result?.projections ?? const <_ForecastProjection>[];
        final selected = projections.isEmpty
            ? null
            : projections.firstWhere(
                (item) => item.pilot == _selectedPilot,
                orElse: () => projections.first,
              );
        final favorite = projections.isNotEmpty ? projections.first : null;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                eyebrow: '05 / Championship forecast',
                title: 'Simulação de título',
                subtitle: 'Compare o modelo estatístico atual com o modelo clássico de reamostragem histórica.',
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'new',
                    icon: Icon(Icons.auto_graph_rounded),
                    label: Text('Nova simulação'),
                  ),
                  ButtonSegment<String>(
                    value: 'legacy',
                    icon: Icon(Icons.history_rounded),
                    label: Text('Simulação antiga'),
                  ),
                ],
                selected: {_simulationMode},
                onSelectionChanged: _running || _legacyRunning
                    ? null
                    : (selection) =>
                          setState(() => _simulationMode = selection.first),
                showSelectedIcon: false,
              ),
              const SizedBox(height: 16),
              if (_simulationMode == 'new') ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 1000;
                    final configuration = TdpCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionLabel('CONFIGURAÇÃO DO MODELO'),
                          const SizedBox(height: 13),
                          _InfoPair(
                            label: 'Etapas registradas',
                            value: '$completed / $_totalRaces',
                          ),
                          const SizedBox(height: 7),
                          _InfoPair(
                            label: 'Corridas restantes',
                            value: '$remaining',
                          ),
                          const SizedBox(height: 7),
                          const _InfoPair(
                            label: 'Simulações por execução',
                            value: '200.000',
                          ),
                          const Divider(height: 24),
                          const Text(
                            'Prior estatístico',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Define quanto o histórico curto de cada piloto é aproximado pela média geral do grid.',
                            style: TextStyle(
                              color: TdpColors.muted,
                              fontSize: 10,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 11),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [1, 2, 3].map((value) {
                              final selectedPrior = value == _prior;
                              return OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: selectedPrior
                                      ? TdpColors.accent.withValues(alpha: 0.12)
                                      : null,
                                  side: BorderSide(
                                    color: selectedPrior
                                        ? TdpColors.accent
                                        : TdpColors.border,
                                  ),
                                  foregroundColor: selectedPrior
                                      ? TdpColors.accent
                                      : TdpColors.text,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: _running
                                    ? null
                                    : () => setState(() {
                                        _prior = value;
                                        _result = null;
                                        _selectedPilot = null;
                                      }),
                                child: Text(
                                  'Prior $value',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            _prior == 1
                                ? 'Prior 1: pouca correção; confia mais no histórico individual.'
                                : _prior == 2
                                ? 'Prior 2: correção moderada entre histórico individual e média do grid.'
                                : 'Prior 3: maior correção; dá mais peso à média geral quando o histórico é curto.',
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 10,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const _InfoPair(
                            label: 'Peso por recência',
                            value: '1,0 • 1,1 • 1,2 • ...',
                          ),
                          const SizedBox(height: 6),
                          const _InfoPair(
                            label: 'Berton',
                            value: '80% de participação',
                          ),
                          const SizedBox(height: 6),
                          const _InfoPair(
                            label: 'Bônus de melhor volta',
                            value: '+1 ponto',
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed:
                                  _running ||
                                      snapshot.standings.isEmpty ||
                                      snapshot.races.isEmpty
                                  ? null
                                  : () => _runForecast(snapshot),
                              icon: _running
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: TdpColors.background,
                                      ),
                                    )
                                  : const Icon(Icons.play_arrow_rounded),
                              label: Text(
                                _running
                                    ? 'Simulando 200.000 campeonatos...'
                                    : 'Executar simulação',
                              ),
                            ),
                          ),
                          if (_running) ...[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(minHeight: 3),
                            const SizedBox(height: 6),
                            const Text(
                              'O cálculo roda fora da interface para manter o aplicativo responsivo.',
                              style: TextStyle(
                                color: TdpColors.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );

                    final resultsPanel = TdpCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionLabel('CHANCES ESTIMADAS DE TÍTULO'),
                          const SizedBox(height: 14),
                          if (_result == null && !_running)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 35),
                              child: Center(
                                child: Text(
                                  'Execute a simulação para calcular as probabilidades.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: TdpColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            )
                          else if (favorite != null) ...[
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: TdpColors.accent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: TdpColors.accent.withValues(
                                    alpha: 0.30,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.emoji_events_rounded,
                                    color: TdpColors.amber,
                                    size: 27,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'FAVORITO PELO MODELO',
                                          style: TextStyle(
                                            color: TdpColors.muted,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          favorite.pilot,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${favorite.titleProbability.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      color: TdpColors.accent,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${_result!.completedRaces}/${_result!.totalRaces} etapas registradas • ${_result!.remainingRaces} restantes • ${_result!.simulations.toString()} simulações • Prior ${_result!.prior} • margem Monte Carlo (95%): ±${favorite.mcUncertainty.toStringAsFixed(2)} p.p.',
                              style: const TextStyle(
                                color: TdpColors.muted,
                                fontSize: 10,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 13),
                            ...projections.map((projection) {
                              final probability =
                                  (projection.titleProbability / 100)
                                      .clamp(0.0, 1.0)
                                      .toDouble();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 13),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            projection.pilot,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${projection.titleProbability.toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            color: TdpColors.accent,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: LinearProgressIndicator(
                                        value: probability,
                                        minHeight: 8,
                                        backgroundColor:
                                            TdpColors.surfaceRaised,
                                        color: TdpColors.accent,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    );

                    return stacked
                        ? Column(
                            children: [
                              configuration,
                              const SizedBox(height: 14),
                              resultsPanel,
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 4, child: configuration),
                              const SizedBox(width: 16),
                              Expanded(flex: 6, child: resultsPanel),
                            ],
                          );
                  },
                ),
                if (_result != null && selected != null) ...[
                  const SizedBox(height: 16),
                  _buildProjectionTable(projections),
                  const SizedBox(height: 16),
                  _buildPilotDetails(selected),
                  const SizedBox(height: 16),
                  _buildStabilityCard(_result!, selected.pilot),
                ],
                const SizedBox(height: 16),
                TdpCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('COMO O MODELO FUNCIONA'),
                      const SizedBox(height: 9),
                      const _ModelStep(
                        number: '01',
                        title: 'Desempenho relativo',
                        body: 'A posição de cada piloto é normalizada pelo tamanho do grid da etapa. Assim, um 2º lugar em uma corrida com poucos participantes não é tratado como equivalente a um 2º lugar em um grid cheio.',
                      ),
                      const _ModelStep(
                        number: '02',
                        title: 'Recência e Prior',
                        body: 'As etapas recebem pesos crescentes de 1,0; 1,1; 1,2 e assim por diante. Média e desvio-padrão individuais são suavizados pela média e dispersão gerais do campeonato, conforme o Prior escolhido.',
                      ),
                      const _ModelStep(
                        number: '03',
                        title: 'Participação futura',
                        body: 'A chance de participar é a proporção de etapas históricas em que o piloto correu. Berton mantém a regra específica de 80% usada no dashboard.',
                      ),
                      const _ModelStep(
                        number: '04',
                        title: 'Melhor volta',
                        body: 'É modelada separadamente do resultado da corrida, combinando ritmo de volta (75%), frequência histórica (15%) e consistência (10%). Há correlação de 25% com o desempenho da corrida; a melhor volta rende +1 ponto.',
                      ),
                      const _ModelStep(
                        number: '05',
                        title: 'Campeonatos simulados',
                        body: 'O processo é repetido 200.000 vezes. Empates em pontos dividem igualmente a chance de título; a posição média também considera o empate.',
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'A margem de 95% mede apenas a oscilação estatística causada pelo número finito de simulações. Ela não mede a incerteza das premissas nem garante o resultado real.',
                        style: TextStyle(
                          color: TdpColors.muted,
                          fontSize: 10,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                _buildLegacySimulation(snapshot),
              ],
              const SizedBox(height: 18),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProjectionTable(List<_ForecastProjection> projections) {
    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('PROJEÇÃO POR PILOTO'),
          const SizedBox(height: 8),
          const Text(
            'Estimativas médias calculadas nas mesmas 200.000 simulações usadas na chance de título.',
            style: TextStyle(color: TdpColors.muted, fontSize: 10),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 22,
              headingTextStyle: const TextStyle(
                color: TdpColors.muted,
                fontSize: 9,
                fontWeight: FontWeight.w900,
              ),
              dataTextStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              columns: const [
                DataColumn(label: Text('PILOTO')),
                DataColumn(label: Text('TÍTULO')),
                DataColumn(label: Text('PONTOS FINAIS')),
                DataColumn(label: Text('POSIÇÃO MÉDIA')),
                DataColumn(label: Text('PARTICIPAÇÕES')),
                DataColumn(label: Text('MELHORES VOLTAS')),
              ],
              rows: projections.map((projection) {
                return DataRow(
                  selected: projection.pilot == _selectedPilot,
                  onSelectChanged: (_) =>
                      setState(() => _selectedPilot = projection.pilot),
                  cells: [
                    DataCell(Text(projection.pilot)),
                    DataCell(
                      Text(
                        '${projection.titleProbability.toStringAsFixed(1)}%',
                      ),
                    ),
                    DataCell(
                      Text(projection.projectedPoints.toStringAsFixed(1)),
                    ),
                    DataCell(
                      Text(projection.expectedFinalPosition.toStringAsFixed(2)),
                    ),
                    DataCell(
                      Text(projection.expectedParticipation.toStringAsFixed(2)),
                    ),
                    DataCell(
                      Text(projection.expectedBestLaps.toStringAsFixed(2)),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Clique em uma linha para abrir a distribuição individual do piloto.',
            style: TextStyle(color: TdpColors.muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _buildPilotDetails(_ForecastProjection projection) {
    final percentiles = [
      ('P10', projection.percentile(0.10)),
      ('P25', projection.percentile(0.25)),
      ('Mediana', projection.percentile(0.50)),
      ('P75', projection.percentile(0.75)),
      ('P90', projection.percentile(0.90)),
    ];

    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('DISTRIBUIÇÃO INDIVIDUAL'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: projection.pilot,
                  decoration: const InputDecoration(
                    labelText: 'Piloto analisado',
                  ),
                  items: (_result?.projections ?? const <_ForecastProjection>[])
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.pilot,
                          child: Text(item.pilot),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _selectedPilot = value),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'CHANCE DE TÍTULO',
                    style: TextStyle(
                      color: TdpColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${projection.titleProbability.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: TdpColors.accent,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricPill(
                label: 'Pontos atuais',
                value: projection.currentPoints.toStringAsFixed(1),
              ),
              _MetricPill(
                label: 'Pontos projetados',
                value: projection.projectedPoints.toStringAsFixed(1),
              ),
              _MetricPill(
                label: 'Posição média',
                value: projection.expectedFinalPosition.toStringAsFixed(2),
              ),
              _MetricPill(
                label: 'Top 3',
                value: '${projection.top3Probability.toStringAsFixed(1)}%',
              ),
              _MetricPill(
                label: 'Participações',
                value: projection.expectedParticipation.toStringAsFixed(2),
              ),
              _MetricPill(
                label: 'Melhores voltas',
                value: projection.expectedBestLaps.toStringAsFixed(2),
              ),
              _MetricPill(
                label: 'Chance de ao menos uma melhor volta',
                value: '${projection.bestLapAnyRate.toStringAsFixed(1)}%',
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'PONTOS FINAIS — PERCENTIS',
            style: TextStyle(
              color: TdpColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: percentiles.map((item) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 5),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: TdpColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Column(
                    children: [
                      Text(
                        item.$1,
                        style: const TextStyle(
                          color: TdpColors.muted,
                          fontSize: 8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$2.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          _HistogramChart(
            title: 'Pontos adicionais nas corridas restantes',
            values: projection.pointsHistogram,
            labels: List.generate(
              projection.pointsHistogram.length,
              (index) => '$index',
            ),
            color: TdpColors.amber,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth > 700;
              final position = _HistogramChart(
                title: 'Posição final',
                values: projection.positionHistogram.skip(1).toList(),
                labels: List.generate(
                  math.max(0, projection.positionHistogram.length - 1).toInt(),
                  (index) => '${index + 1}º',
                ),
                color: TdpColors.cyan,
              );
              final participation = _HistogramChart(
                title: 'Participações futuras',
                values: projection.participationHistogram,
                labels: List.generate(
                  projection.participationHistogram.length,
                  (index) => '$index',
                ),
                color: TdpColors.accent,
              );
              final bestLaps = _HistogramChart(
                title: 'Melhores voltas conquistadas',
                values: projection.bestLapHistogram,
                labels: List.generate(
                  projection.bestLapHistogram.length,
                  (index) => '$index',
                ),
                color: TdpColors.lime,
              );
              if (twoColumns) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: position),
                        const SizedBox(width: 14),
                        Expanded(child: participation),
                      ],
                    ),
                    const SizedBox(height: 14),
                    bestLaps,
                  ],
                );
              }
              return Column(
                children: [
                  position,
                  const SizedBox(height: 14),
                  participation,
                  const SizedBox(height: 14),
                  bestLaps,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'A distribuição de pontos soma somente o que foi conquistado nas etapas futuras. Os percentis acima acrescentam essa distribuição à pontuação atual.',
            style: const TextStyle(
              color: TdpColors.muted,
              fontSize: 9,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStabilityCard(_ForecastRun result, String selectedPilot) {
    final points = result.stability.map((sample) {
      return sample.probabilities[selectedPilot] ?? 0;
    }).toList();

    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('ESTABILIDADE DA PROBABILIDADE'),
          const SizedBox(height: 6),
          const Text(
            'Chance acumulada de título conforme as 200.000 simulações são concluídas.',
            style: TextStyle(color: TdpColors.muted, fontSize: 10),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 105,
            width: double.infinity,
            child: _StabilityChart(values: points),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '1.000 simulações',
                style: TextStyle(color: TdpColors.muted, fontSize: 9),
              ),
              Text(
                '${result.stability.isNotEmpty ? result.stability.last.simulations.toString() : result.simulations.toString()} simulações • $selectedPilot',
                style: const TextStyle(color: TdpColors.muted, fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ForecastRun {
  const _ForecastRun({
    required this.projections,
    required this.simulations,
    required this.completedRaces,
    required this.remainingRaces,
    required this.totalRaces,
    required this.prior,
    required this.stability,
  });

  final List<_ForecastProjection> projections;
  final int simulations;
  final int completedRaces;
  final int remainingRaces;
  final int totalRaces;
  final int prior;
  final List<_StabilitySample> stability;

  factory _ForecastRun.fromMap(Map<String, Object?> map) {
    final rawProjections = (map['pilots'] as List? ?? const [])
        .map(
          (item) => _ForecastProjection.fromMap(
            Map<String, Object?>.from(item as Map),
          ),
        )
        .toList();
    final rawStability = (map['stability'] as List? ?? const [])
        .map(
          (item) =>
              _StabilitySample.fromMap(Map<String, Object?>.from(item as Map)),
        )
        .toList();
    return _ForecastRun(
      projections: rawProjections,
      simulations: (map['simulations'] as num?)?.toInt() ?? 0,
      completedRaces: (map['completedRaces'] as num?)?.toInt() ?? 0,
      remainingRaces: (map['remainingRaces'] as num?)?.toInt() ?? 0,
      totalRaces: (map['totalRaces'] as num?)?.toInt() ?? 10,
      prior: (map['prior'] as num?)?.toInt() ?? 3,
      stability: rawStability,
    );
  }
}

class _ForecastProjection {
  const _ForecastProjection({
    required this.pilot,
    required this.currentPoints,
    required this.projectedPoints,
    required this.titleProbability,
    required this.mcUncertainty,
    required this.expectedParticipation,
    required this.expectedFinalPosition,
    required this.expectedBestLaps,
    required this.bestLapAnyRate,
    required this.top3Probability,
    required this.pointsHistogram,
    required this.positionHistogram,
    required this.participationHistogram,
    required this.bestLapHistogram,
  });

  final String pilot;
  final double currentPoints;
  final double projectedPoints;
  final double titleProbability;
  final double mcUncertainty;
  final double expectedParticipation;
  final double expectedFinalPosition;
  final double expectedBestLaps;
  final double bestLapAnyRate;
  final double top3Probability;
  final List<int> pointsHistogram;
  final List<int> positionHistogram;
  final List<int> participationHistogram;
  final List<int> bestLapHistogram;

  factory _ForecastProjection.fromMap(Map<String, Object?> map) {
    List<int> histogram(String key) => (map[key] as List? ?? const [])
        .map((value) => (value as num).toInt())
        .toList();
    double number(String key) => (map[key] as num?)?.toDouble() ?? 0;
    return _ForecastProjection(
      pilot: map['pilot']?.toString() ?? '',
      currentPoints: number('currentPoints'),
      projectedPoints: number('projectedPoints'),
      titleProbability: number('titleProbability'),
      mcUncertainty: number('mcUncertainty'),
      expectedParticipation: number('expectedParticipation'),
      expectedFinalPosition: number('expectedFinalPosition'),
      expectedBestLaps: number('expectedBestLaps'),
      bestLapAnyRate: number('bestLapAnyRate'),
      top3Probability: number('top3Probability'),
      pointsHistogram: histogram('pointsHistogram'),
      positionHistogram: histogram('positionHistogram'),
      participationHistogram: histogram('participationHistogram'),
      bestLapHistogram: histogram('bestLapHistogram'),
    );
  }

  double percentile(double quantile) {
    final total = pointsHistogram.fold<int>(0, (sum, value) => sum + value);
    if (total <= 0) return currentPoints;
    final target = math.max(1, (total * quantile).ceil()).toInt();
    var cumulative = 0;
    for (var i = 0; i < pointsHistogram.length; i++) {
      cumulative += pointsHistogram[i];
      if (cumulative >= target) return currentPoints + i;
    }
    return currentPoints + pointsHistogram.length - 1;
  }
}

class _LegacyForecastRun {
  const _LegacyForecastRun({
    required this.projections,
    required this.simulations,
    required this.completedRaces,
    required this.remainingRaces,
    required this.totalRaces,
  });

  final List<_LegacyProjection> projections;
  final int simulations;
  final int completedRaces;
  final int remainingRaces;
  final int totalRaces;

  factory _LegacyForecastRun.fromMap(Map<String, Object?> map) {
    final projections = (map['pilots'] as List? ?? const [])
        .map(
          (item) =>
              _LegacyProjection.fromMap(Map<String, Object?>.from(item as Map)),
        )
        .toList();
    return _LegacyForecastRun(
      projections: projections,
      simulations: (map['simulations'] as num?)?.toInt() ?? 0,
      completedRaces: (map['completedRaces'] as num?)?.toInt() ?? 0,
      remainingRaces: (map['remainingRaces'] as num?)?.toInt() ?? 0,
      totalRaces: (map['totalRaces'] as num?)?.toInt() ?? 10,
    );
  }
}

class _LegacyProjection {
  const _LegacyProjection({
    required this.pilot,
    required this.currentPoints,
    required this.projectedPoints,
    required this.titleProbability,
    required this.expectedPosition,
    required this.expectedParticipation,
    required this.attendanceProbability,
    required this.top3Probability,
    required this.futurePointsHistogram,
  });

  final String pilot;
  final double currentPoints;
  final double projectedPoints;
  final double titleProbability;
  final double expectedPosition;
  final double expectedParticipation;
  final double attendanceProbability;
  final double top3Probability;
  final List<int> futurePointsHistogram;

  factory _LegacyProjection.fromMap(Map<String, Object?> map) {
    double number(String key) => (map[key] as num?)?.toDouble() ?? 0;
    final histogram = (map['futurePointsHistogram'] as List? ?? const [])
        .map((value) => (value as num).toInt())
        .toList();
    return _LegacyProjection(
      pilot: map['pilot']?.toString() ?? '',
      currentPoints: number('currentPoints'),
      projectedPoints: number('projectedPoints'),
      titleProbability: number('titleProbability'),
      expectedPosition: number('expectedPosition'),
      expectedParticipation: number('expectedParticipation'),
      attendanceProbability: number('attendanceProbability'),
      top3Probability: number('top3Probability'),
      futurePointsHistogram: histogram,
    );
  }

  double percentile(double quantile) {
    final total = futurePointsHistogram.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    if (total <= 0) return 0;
    final target = math.max(1, (total * quantile).ceil()).toInt();
    var cumulative = 0;
    for (var i = 0; i < futurePointsHistogram.length; i++) {
      cumulative += futurePointsHistogram[i];
      if (cumulative >= target) return i.toDouble();
    }
    return (futurePointsHistogram.length - 1).toDouble();
  }
}

class _StabilitySample {
  const _StabilitySample({
    required this.simulations,
    required this.probabilities,
  });

  final int simulations;
  final Map<String, double> probabilities;

  factory _StabilitySample.fromMap(Map<String, Object?> map) {
    final raw = Map<String, Object?>.from(
      map['probabilities'] as Map? ?? const {},
    );
    return _StabilitySample(
      simulations: (map['simulations'] as num?)?.toInt() ?? 0,
      probabilities: raw.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.value);
  final String value;

  @override
  Widget build(BuildContext context) => Text(
    value,
    style: const TextStyle(
      color: TdpColors.accent,
      fontSize: 10,
      letterSpacing: 1.4,
      fontWeight: FontWeight.w900,
    ),
  );
}

class _InfoPair extends StatelessWidget {
  const _InfoPair({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: TdpColors.muted, fontSize: 10),
        ),
      ),
      Text(
        value,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
      ),
    ],
  );
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: TdpColors.surfaceRaised,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: TdpColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: TdpColors.muted, fontSize: 8),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );
}

class _ModelStep extends StatelessWidget {
  const _ModelStep({
    required this.number,
    required this.title,
    required this.body,
  });
  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 27,
          height: 27,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: TdpColors.surfaceRaised,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: TdpColors.accent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(
                  color: TdpColors.muted,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _HistogramChart extends StatelessWidget {
  const _HistogramChart({
    required this.title,
    required this.values,
    required this.labels,
    required this.color,
  });

  final String title;
  final List<int> values;
  final List<String> labels;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final bucketSize = values.length > 24 ? (values.length / 24).ceil() : 1;
    final compactValues = <int>[];
    final compactLabels = <String>[];
    for (var start = 0; start < values.length; start += bucketSize) {
      final end = math.min(values.length, start + bucketSize).toInt();
      var total = 0;
      for (var i = start; i < end; i++) {
        total += values[i];
      }
      compactValues.add(total);
      compactLabels.add(
        bucketSize == 1 ? labels[start] : '${labels[start]}–${labels[end - 1]}',
      );
    }

    final maximum = compactValues.fold<int>(
      1,
      (previous, value) => previous > value ? previous : value,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 7),
        SizedBox(
          height: 106,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(compactValues.length, (index) {
              final count = compactValues[index];
              final ratio = count / maximum;
              return Expanded(
                child: Tooltip(
                  message:
                      '${compactLabels[index]}: ${count.toString()} simulações',
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: compactValues.length > 16 ? 1 : 3,
                    ),
                    height: 92 * ratio + 2,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.25 + (0.75 * ratio)),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(compactLabels.length, (index) {
            final show =
                compactLabels.length <= 12 ||
                index == 0 ||
                index == compactLabels.length - 1 ||
                index %
                        math
                            .max(1, (compactLabels.length / 6).floor())
                            .toInt() ==
                    0;
            return Expanded(
              child: Text(
                show ? compactLabels[index] : '',
                textAlign: TextAlign.center,
                overflow: TextOverflow.clip,
                style: const TextStyle(color: TdpColors.muted, fontSize: 7),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _StabilityChart extends StatelessWidget {
  const _StabilityChart({required this.values});
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StabilityPainter(values),
      child: const SizedBox.expand(),
    );
  }
}

class _StabilityPainter extends CustomPainter {
  _StabilityPainter(this.values);
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = TdpColors.border
      ..strokeWidth = 1;
    final linePaint = Paint()
      ..color = TdpColors.accent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (var row = 0; row < 4; row++) {
      final y = (size.height - 8) * row / 3 + 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (values.isEmpty) return;
    final minValue = math
        .max(0.0, values.reduce((a, b) => a < b ? a : b) - 2)
        .toDouble();
    final maxValue = math
        .min(100.0, values.reduce((a, b) => a > b ? a : b) + 2)
        .toDouble();
    final range = math.max(1.0, maxValue - minValue).toDouble();
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width
          : (size.width * i / (values.length - 1));
      final normalized = (values[i] - minValue) / range;
      final y = size.height - 5 - (normalized * (size.height - 10));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, linePaint);
    final last = values.last;
    final lastY =
        size.height - 5 - (((last - minValue) / range) * (size.height - 10));
    canvas.drawCircle(
      Offset(size.width, lastY),
      3.5,
      Paint()..color = TdpColors.lime,
    );
  }

  @override
  bool shouldRepaint(covariant _StabilityPainter oldDelegate) =>
      !listEquals(oldDelegate.values, values);
}
