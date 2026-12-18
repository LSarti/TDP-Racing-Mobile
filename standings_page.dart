import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/driver_avatar.dart';
import 'package:tdp_racing_next/core/widgets/podium_widget.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class StandingsPage extends ConsumerStatefulWidget {
  const StandingsPage({super.key});

  @override
  ConsumerState<StandingsPage> createState() => _StandingsPageState();
}

class _StandingsPageState extends ConsumerState<StandingsPage> {
  Set<int> _selectedDriverIds = <int>{};
  Set<int> _selectedRaceIds = <int>{};
  Set<int> _knownDriverIds = <int>{};
  Set<int> _knownRaceIds = <int>{};
  bool _filtersInitialized = false;

  void _syncFilters(AppSnapshot snapshot) {
    final driverIds = snapshot.drivers.map((driver) => driver.id).toSet();
    final raceIds = snapshot.races.map((race) => race.id).toSet();
    if (!_filtersInitialized) {
      _selectedDriverIds = Set<int>.from(driverIds);
      _selectedRaceIds = Set<int>.from(raceIds);
      _filtersInitialized = true;
    } else {
      final hadAllDrivers =
          _knownDriverIds.isNotEmpty &&
          _knownDriverIds.every(_selectedDriverIds.contains);
      final hadAllRaces =
          _knownRaceIds.isNotEmpty &&
          _knownRaceIds.every(_selectedRaceIds.contains);
      final addedDrivers = driverIds.difference(_knownDriverIds);
      final addedRaces = raceIds.difference(_knownRaceIds);
      _selectedDriverIds = _selectedDriverIds.intersection(driverIds);
      _selectedRaceIds = _selectedRaceIds.intersection(raceIds);
      if (hadAllDrivers) _selectedDriverIds.addAll(addedDrivers);
      if (hadAllRaces) _selectedRaceIds.addAll(addedRaces);
    }
    _knownDriverIds = driverIds;
    _knownRaceIds = raceIds;
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(appSnapshotProvider);
    return snapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Não foi possível carregar a classificação: $error'),
      ),
      data: (data) {
        _syncFilters(data);
        final filtered = _calculateStandings(data);
        final selectedRaces = data.races
            .where((race) => _selectedRaceIds.contains(race.id))
            .toList();
        final filteredResults = data.results
            .where(
              (row) =>
                  _selectedRaceIds.contains(row.raceId) &&
                  _selectedDriverIds.contains(row.driverId),
            )
            .toList();
        final raceCount = filteredResults
            .map((row) => row.raceId)
            .toSet()
            .length;
        final leader = filtered.isEmpty ? null : filtered.first;

        final filters = _buildFilters(data);
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 1050
                    ? 4
                    : constraints.maxWidth > 620
                    ? 2
                    : 1;
                return GridView.count(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: columns == 4
                      ? 2.0
                      : columns == 2
                      ? 2.25
                      : 4.4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StandingsKpi(
                      label: 'Corridas filtradas',
                      value: '$raceCount',
                      icon: Icons.flag_rounded,
                    ),
                    _StandingsKpi(
                      label: 'Pilotos selecionados',
                      value: '${filtered.length}',
                      icon: Icons.groups_rounded,
                      accent: TdpColors.cyan,
                    ),
                    _StandingsKpi(
                      label: 'Líder do recorte',
                      value: leader?.driver.name ?? '—',
                      caption:
                          '${leader?.points.toStringAsFixed(0) ?? '0'} pontos',
                      icon: Icons.emoji_events_rounded,
                      accent: TdpColors.amber,
                    ),
                    _StandingsKpi(
                      label: 'Resultados considerados',
                      value: '${filteredResults.length}',
                      icon: Icons.dataset_rounded,
                      accent: TdpColors.lime,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 13),
            TdpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Top 3 do recorte'),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    const _EmptyFilterState()
                  else
                    PodiumWidget(standings: filtered.take(3).toList()),
                ],
              ),
            ),
            const SizedBox(height: 13),
            TdpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(
                    'Evolução do Top 5 no campeonato',
                    trailing: _SmallTag('FILTROS APLICADOS'),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 275,
                    child: filtered.isEmpty || selectedRaces.isEmpty
                        ? const _EmptyFilterState()
                        : _FilteredStandingsChart(
                            snapshot: data,
                            standings: filtered.take(5).toList(),
                            races: selectedRaces,
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 900;
                final ranking = _buildRanking(filtered);
                final races = _buildRaceGrid(
                  data: data,
                  races: selectedRaces,
                  selectedDriverIds: _selectedDriverIds,
                );
                if (compact) {
                  return Column(
                    children: [ranking, const SizedBox(height: 13), races],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: ranking),
                    const SizedBox(width: 13),
                    Expanded(flex: 5, child: races),
                  ],
                );
              },
            ),
            const SizedBox(height: 13),
            TdpCard(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 420;
                  const description = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chance estimada de título',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Abra a simulação para comparar o modelo COPA TDP com a reamostragem histórica.',
                        style: TextStyle(
                          color: TdpColors.muted,
                          fontSize: 10,
                          height: 1.5,
                        ),
                      ),
                    ],
                  );
                  final action = FilledButton.icon(
                    onPressed: () => context.go('/forecast'),
                    icon: const Icon(Icons.insights_rounded),
                    label: const Text('Ver simulações'),
                  );
                  if (narrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        description,
                        const SizedBox(height: 12),
                        Align(alignment: Alignment.centerRight, child: action),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      const Expanded(child: description),
                      const SizedBox(width: 12),
                      action,
                    ],
                  );
                },
              ),
            ),
          ],
        );

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                eyebrow: '02 / Championship',
                title: 'Classificação',
                subtitle: 'Explore o campeonato por etapa e por piloto, acompanhe o Top 5 e compare os resultados.',
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 1120) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [filters, const SizedBox(height: 13), content],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 286, child: filters),
                      const SizedBox(width: 14),
                      Expanded(child: content),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
            ],
          ),
        );
      },
    );
  }

  List<DriverStanding> _calculateStandings(AppSnapshot snapshot) {
    final standings = <DriverStanding>[];
    final selectedRows = snapshot.results.where(
      (row) =>
          _selectedDriverIds.contains(row.driverId) &&
          _selectedRaceIds.contains(row.raceId),
    );

    for (final driver in snapshot.drivers) {
      if (!_selectedDriverIds.contains(driver.id)) continue;
      final rows = selectedRows
          .where((row) => row.driverId == driver.id)
          .toList();
      if (rows.isEmpty) continue;
      final laps =
          rows
              .where((row) => row.bestLapMs != null && row.bestLapMs! > 0)
              .map((row) => row.bestLapMs!)
              .toList()
            ..sort();
      standings.add(
        DriverStanding(
          driver: driver,
          points: rows.fold<double>(
            0,
            (sum, row) => sum + snapshot.pointsForResult(row),
          ),
          starts: rows.length,
          wins: rows.where((row) => row.position == 1).length,
          podiums: rows.where((row) => row.position <= 3).length,
          bestLapMs: laps.isEmpty ? null : laps.first,
          raceResults: rows,
        ),
      );
    }
    standings.sort((a, b) {
      final byPoints = b.points.compareTo(a.points);
      if (byPoints != 0) return byPoints;
      // Desempate alfabético, igual ao ranking do Desktop 0.4.3.
      return a.driver.name.compareTo(b.driver.name);
    });
    return standings;
  }

  Widget _buildFilters(AppSnapshot snapshot) {
    final drivers = snapshot.drivers.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final races = snapshot.races;

    return TdpCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'SELEÇÃO DO CAMPEONATO',
                  style: TextStyle(
                    color: TdpColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Icon(Icons.filter_alt_rounded, color: TdpColors.accent, size: 18),
            ],
          ),
          const SizedBox(height: 15),
          _FilterHeading(
            title: 'Selecionar corrida',
            selected: _selectedRaceIds.length,
            total: races.length,
            onAll: () => setState(
              () => _selectedRaceIds = races.map((race) => race.id).toSet(),
            ),
            onClear: () => setState(() => _selectedRaceIds.clear()),
          ),
          const SizedBox(height: 8),
          ...races.map(
            (race) => _FilterCheck(
              label: race.name,
              selected: _selectedRaceIds.contains(race.id),
              onChanged: (value) => setState(() {
                if (value) {
                  _selectedRaceIds.add(race.id);
                } else {
                  _selectedRaceIds.remove(race.id);
                }
              }),
            ),
          ),
          const Divider(height: 22),
          _FilterHeading(
            title: 'Selecionar piloto',
            selected: _selectedDriverIds.length,
            total: drivers.length,
            onAll: () => setState(
              () => _selectedDriverIds = drivers
                  .map((driver) => driver.id)
                  .toSet(),
            ),
            onClear: () => setState(() => _selectedDriverIds.clear()),
          ),
          const SizedBox(height: 8),
          ...drivers.map(
            (driver) => _FilterCheck(
              label: driver.name,
              selected: _selectedDriverIds.contains(driver.id),
              avatar: DriverAvatar(driver: driver, size: 25),
              onChanged: (value) => setState(() {
                if (value) {
                  _selectedDriverIds.add(driver.id);
                } else {
                  _selectedDriverIds.remove(driver.id);
                }
              }),
            ),
          ),
          const Divider(height: 22),
          Text(
            '${_selectedRaceIds.length} de ${races.length} etapas • '
            '${_selectedDriverIds.length} de ${drivers.length} pilotos',
            style: const TextStyle(
              color: TdpColors.muted,
              fontSize: 9,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRanking(List<DriverStanding> standings) {
    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Classificação geral'),
          const SizedBox(height: 10),
          if (standings.isEmpty)
            const _EmptyFilterState()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStatePropertyAll(
                  TdpColors.surfaceRaised,
                ),
                columns: const [
                  DataColumn(label: Text('#')),
                  DataColumn(label: Text('Piloto')),
                  DataColumn(label: Text('Pontos')),
                  DataColumn(label: Text('Vitórias')),
                  DataColumn(label: Text('Pódios')),
                  DataColumn(label: Text('Etapas')),
                  DataColumn(label: Text('Melhor volta')),
                ],
                rows: standings.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          '${index + 1}'.padLeft(2, '0'),
                          style: TextStyle(
                            color: index == 0
                                ? TdpColors.amber
                                : TdpColors.muted,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DriverAvatar(driver: item.driver, size: 29),
                            const SizedBox(width: 8),
                            Text(
                              item.driver.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          item.points.toStringAsFixed(0),
                          style: const TextStyle(
                            color: TdpColors.accent,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      DataCell(Text('${item.wins}')),
                      DataCell(Text('${item.podiums}')),
                      DataCell(Text('${item.starts}')),
                      DataCell(Text(formatLapTime(item.bestLapMs))),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRaceGrid({
    required AppSnapshot data,
    required List<Race> races,
    required Set<int> selectedDriverIds,
  }) {
    return TdpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Corridas do recorte'),
          const SizedBox(height: 10),
          if (races.isEmpty)
            const _EmptyFilterState()
          else
            ...races.map((race) {
              final results = data
                  .resultsForRace(race.id)
                  .where((row) => selectedDriverIds.contains(row.driverId))
                  .toList();
              final first = results.isEmpty ? null : results.first;
              final winner = first == null
                  ? null
                  : data.driverById(first.driverId);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: TdpColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: TdpColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          race.trackCode == 'dreamcar'
                              ? Icons.route_rounded
                              : Icons.flag_rounded,
                          color: TdpColors.accent,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            race.name,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          '${results.length} resultados',
                          style: const TextStyle(
                            color: TdpColors.muted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                    if (first != null && winner != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          DriverAvatar(driver: winner, size: 25),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              winner.name,
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                          Text(
                            '${data.pointsForResult(first).toStringAsFixed(0)} pts',
                            style: const TextStyle(
                              color: TdpColors.amber,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _FilteredStandingsChart extends StatelessWidget {
  const _FilteredStandingsChart({
    required this.snapshot,
    required this.standings,
    required this.races,
  });

  final AppSnapshot snapshot;
  final List<DriverStanding> standings;
  final List<Race> races;

  static const _seriesColors = <Color>[
    TdpColors.accent,
    TdpColors.amber,
    TdpColors.cyan,
    TdpColors.lime,
    TdpColors.bronze,
  ];

  @override
  Widget build(BuildContext context) {
    if (standings.isEmpty || races.isEmpty) return const _EmptyFilterState();

    var maxPoints = 0.0;
    final series = <LineChartBarData>[];
    for (var pilotIndex = 0; pilotIndex < standings.length; pilotIndex++) {
      final standing = standings[pilotIndex];
      var cumulative = 0.0;
      final spots = <FlSpot>[];
      for (var raceIndex = 0; raceIndex < races.length; raceIndex++) {
        final result = _findResult(standing.raceResults, races[raceIndex].id);
        if (result case final validResult?) {
          cumulative += snapshot.pointsForResult(validResult);
        }
        maxPoints = math.max(maxPoints, cumulative).toDouble();
        spots.add(FlSpot(raceIndex.toDouble(), cumulative));
      }
      series.add(
        LineChartBarData(
          spots: spots,
          isCurved: false,
          color: _seriesColors[pilotIndex % _seriesColors.length],
          barWidth: 3,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(show: false),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: math.max(1, races.length - 1).toDouble(),
              minY: 0,
              maxY: math.max(5.0, maxPoints + 5).toDouble(),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: TdpColors.border, strokeWidth: .7),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: const TextStyle(
                        color: TdpColors.muted,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= races.length)
                        return const SizedBox.shrink();
                      final name = races[index].name;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          name.length > 10 ? name.substring(0, 10) : name,
                          style: const TextStyle(
                            color: TdpColors.muted,
                            fontSize: 8,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: series,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: List.generate(standings.length, (index) {
            final standing = standings[index];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _seriesColors[index % _seriesColors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  standing.driver.name,
                  style: const TextStyle(color: TdpColors.muted, fontSize: 9),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  RaceResult? _findResult(List<RaceResult> results, int raceId) {
    for (final row in results) {
      if (row.raceId == raceId) return row;
    }
    return null;
  }
}

class _FilterHeading extends StatelessWidget {
  const _FilterHeading({
    required this.title,
    required this.selected,
    required this.total,
    required this.onAll,
    required this.onClear,
  });

  final String title;
  final int selected;
  final int total;
  final VoidCallback onAll;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
        ),
      ),
      Text(
        '$selected/$total',
        style: const TextStyle(color: TdpColors.muted, fontSize: 9),
      ),
      const SizedBox(width: 5),
      TextButton(
        onPressed: onAll,
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text(
          'Todos',
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800),
        ),
      ),
      TextButton(
        onPressed: onClear,
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text(
          'Limpar',
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800),
        ),
      ),
    ],
  );
}

class _FilterCheck extends StatelessWidget {
  const _FilterCheck({
    required this.label,
    required this.selected,
    required this.onChanged,
    this.avatar,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final Widget? avatar;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onChanged(!selected),
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: selected,
              onChanged: (value) => onChanged(value ?? false),
              activeColor: TdpColors.accent,
              visualDensity: VisualDensity.compact,
            ),
          ),
          if (avatar case final avatarWidget?) ...[
            const SizedBox(width: 5),
            avatarWidget,
          ],
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? TdpColors.text : TdpColors.muted,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _StandingsKpi extends StatelessWidget {
  const _StandingsKpi({
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.accent = TdpColors.accent,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .13),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accent, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(color: TdpColors.muted, fontSize: 9),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (caption case final captionText?)
                Text(captionText, style: TextStyle(color: accent, fontSize: 9)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SmallTag extends StatelessWidget {
  const _SmallTag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: TdpColors.muted,
      fontSize: 8,
      fontWeight: FontWeight.w900,
      letterSpacing: 1.0,
    ),
  );
}

class _EmptyFilterState extends StatelessWidget {
  const _EmptyFilterState();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 22),
    child: Center(
      child: Text(
        'Nenhum resultado para os filtros selecionados.',
        textAlign: TextAlign.center,
        style: TextStyle(color: TdpColors.muted, fontSize: 10),
      ),
    ),
  );
}
