import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/services/photo_storage_service.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/driver_avatar.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class DriversPage extends ConsumerStatefulWidget {
  const DriversPage({super.key});

  @override
  ConsumerState<DriversPage> createState() => _DriversPageState();
}

class _DriversPageState extends ConsumerState<DriversPage> {
  int? _selectedDriverId;

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(appSnapshotProvider);
    return snapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Erro ao carregar pilotos: $error')),
      data: (data) {
        final drivers = data.drivers.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        if (drivers.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                eyebrow: '03 / Driver profiles',
                title: 'Pilotos',
                subtitle: 'Selecione e acompanhe o desempenho individual de cada competidor.',
                trailing: isMobileReadOnly ? null : FilledButton.icon(
                  onPressed: () => _addDriver(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Novo piloto'),
                ),
              ),
              const Expanded(
                child: Center(child: Text('Nenhum piloto cadastrado ainda.')),
              ),
            ],
          );
        }

        final selected = drivers.firstWhere(
          (driver) => driver.id == _selectedDriverId,
          orElse: () => _defaultDriver(data, drivers),
        );
        final standings = data.standings;
        final selectedStanding = _standingFor(standings, selected.id);

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                eyebrow: '03 / Driver profiles',
                title: 'Pilotos',
                subtitle: 'Selecione um competidor para consultar o perfil, a evolução e o histórico de resultados.',
                trailing: isMobileReadOnly ? null : FilledButton.icon(
                  onPressed: () => _addDriver(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Novo piloto'),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 1050;
                  final selector = _buildSelector(
                    drivers: drivers,
                    snapshot: data,
                    selectedDriver: selected,
                  );
                  final profile = _buildProfile(
                    snapshot: data,
                    driver: selected,
                    standing: selectedStanding,
                  );
                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [selector, const SizedBox(height: 14), profile],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 286, child: selector),
                      const SizedBox(width: 16),
                      Expanded(child: profile),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Driver _defaultDriver(AppSnapshot snapshot, List<Driver> drivers) {
    if (drivers.isEmpty) {
      throw StateError('No drivers available');
    }
    if (snapshot.standings.isNotEmpty) {
      return snapshot.standings.first.driver;
    }
    return drivers.first;
  }

  Widget _buildSelector({
    required List<Driver> drivers,
    required AppSnapshot snapshot,
    required Driver selectedDriver,
  }) {
    return TdpCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'SELECIONAR PILOTO',
                  style: TextStyle(
                    color: TdpColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              Text(
                '${drivers.length}',
                style: const TextStyle(
                  color: TdpColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...drivers.map((driver) {
            final active = driver.id == selectedDriver.id;
            final standing = _standingFor(snapshot.standings, driver.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selectedDriverId = driver.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: active
                          ? TdpColors.accent.withValues(alpha: .12)
                          : TdpColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active
                            ? TdpColors.accent.withValues(alpha: .65)
                            : TdpColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        DriverAvatar(driver: driver, size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                driver.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: active ? TdpColors.text : null,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                standing == null
                                    ? 'Sem resultados'
                                    : '${standing.starts} corridas • ${standing.points.toStringAsFixed(0)} pts',
                                style: const TextStyle(
                                  color: TdpColors.muted,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (active)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: TdpColors.accent,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Divider(height: 22),
          const Text(
            'Escolha um piloto para atualizar os indicadores, gráficos e resultados ao lado.',
            style: TextStyle(color: TdpColors.muted, fontSize: 9, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile({
    required AppSnapshot snapshot,
    required Driver driver,
    required DriverStanding? standing,
  }) {
    final raceOrder = <int, int>{
      for (var i = 0; i < snapshot.races.length; i++) snapshot.races[i].id: i,
    };
    final rows =
        snapshot.results.where((row) => row.driverId == driver.id).toList()
          ..sort(
            (a, b) =>
                (raceOrder[a.raceId] ?? 0).compareTo(raceOrder[b.raceId] ?? 0),
          );

    final points = rows.fold<double>(
      0,
      (sum, row) => sum + snapshot.pointsForResult(row),
    );
    final wins = rows.where((row) => row.position == 1).length;
    final podiums = rows.where((row) => row.position <= 3).length;
    final bestPosition = rows.isEmpty
        ? null
        : rows.map((row) => row.position).reduce((a, b) => a < b ? a : b);
    final lapTimes = rows
        .map((row) => row.bestLapMs)
        .whereType<int>()
        .where((value) => value > 0)
        .toList();
    final bestLap = lapTimes.isEmpty
        ? null
        : lapTimes.reduce((a, b) => a < b ? a : b);
    final averagePoints = rows.isEmpty ? 0.0 : points / rows.length;
    // Replica a métrica Consistência do Desktop 0.4.3:
    // 100 - (posição média - 1) * 12, limitada ao mínimo de zero.
    final averagePosition = rows.isEmpty
        ? 0.0
        : rows.fold<double>(0, (sum, row) => sum + row.position) / rows.length;
    final regularity = rows.isEmpty
        ? 0.0
        : math.max(0.0, 100 - (averagePosition - 1) * 12).toDouble();
    final podiumRate = rows.isEmpty ? 0.0 : podiums / rows.length * 100;
    final rank = standing == null
        ? null
        : snapshot.standings.indexWhere((item) => item.driver.id == driver.id) +
              1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TdpCard(
          padding: const EdgeInsets.all(0),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF272B2F), Color(0xFF101417)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(17),
            ),
            padding: const EdgeInsets.all(18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 620;
                final photo = Column(
                  children: [
                    DriverAvatar(driver: driver, size: compact ? 118 : 154),
                    if (!isMobileReadOnly) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _changePhoto(driver),
                        icon: const Icon(Icons.add_a_photo_outlined, size: 15),
                        label: const Text('Alterar foto'),
                      ),
                    ],
                  ],
                );
                final identity = Column(
                  crossAxisAlignment: compact
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'COPA TDP • PERFIL DO COMPETIDOR',
                      style: TextStyle(
                        color: TdpColors.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      driver.name.toUpperCase(),
                      textAlign: compact ? TextAlign.center : TextAlign.left,
                      style: TextStyle(
                        fontSize: compact ? 29 : 42,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        letterSpacing: -1.3,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      rank == null
                          ? 'AINDA SEM POSIÇÃO NO CAMPEONATO'
                          : '#$rank NO CAMPEONATO',
                      style: const TextStyle(
                        color: TdpColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      standing == null
                          ? 'Piloto cadastrado. Importe resultados para acompanhar seu desempenho.'
                          : '${standing.starts} participações • $wins vitórias • $podiums pódios',
                      textAlign: compact ? TextAlign.center : TextAlign.left,
                      style: const TextStyle(
                        color: TdpColors.muted,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      alignment: compact
                          ? WrapAlignment.center
                          : WrapAlignment.start,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeroMini(
                          label: 'PONTOS',
                          value: points.toStringAsFixed(0),
                        ),
                        _HeroMini(label: 'CORRIDAS', value: '${rows.length}'),
                        _HeroMini(label: 'VITÓRIAS', value: '$wins'),
                        _HeroMini(label: 'PÓDIOS', value: '$podiums'),
                      ],
                    ),
                  ],
                );
                if (compact) {
                  return Column(
                    children: [photo, const SizedBox(height: 16), identity],
                  );
                }
                return Row(
                  children: [
                    SizedBox(width: 180, child: photo),
                    const SizedBox(width: 22),
                    Expanded(child: identity),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 1100
                ? 4
                : constraints.maxWidth > 640
                ? 3
                : 2;
            final metricItems = <Widget>[
              _ProfileMetric(
                icon: Icons.monetization_on_outlined,
                label: 'PONTOS',
                value: points.toStringAsFixed(0),
              ),
              _ProfileMetric(
                icon: Icons.flag_outlined,
                label: 'CORRIDAS',
                value: '${rows.length}',
              ),
              _ProfileMetric(
                icon: Icons.timer_outlined,
                label: 'MELHOR TEMPO',
                value: formatLapTime(bestLap),
              ),
              _ProfileMetric(
                icon: Icons.military_tech_outlined,
                label: 'MELHOR POSIÇÃO',
                value: bestPosition == null ? '—' : '$bestPositionº',
              ),
              _ProfileMetric(
                icon: Icons.emoji_events_outlined,
                label: 'VITÓRIAS',
                value: '$wins',
              ),
              _ProfileMetric(
                icon: Icons.leaderboard_outlined,
                label: 'POSIÇÃO',
                value: rank == null ? '—' : '#$rank',
              ),
              _ProfileMetric(
                icon: Icons.calculate_outlined,
                label: 'MÉDIA DE PONTOS',
                value: averagePoints.toStringAsFixed(1),
              ),
              _ProfileMetric(
                icon: Icons.speed_outlined,
                label: 'CONSISTÊNCIA',
                value: '${regularity.toStringAsFixed(0)}%',
              ),
              _ProfileMetric(
                icon: Icons.podcasts_outlined,
                label: 'TAXA DE PÓDIO',
                value: '${podiumRate.toStringAsFixed(1)}%',
              ),
            ];
            return GridView.count(
              crossAxisCount: count,
              crossAxisSpacing: 9,
              mainAxisSpacing: 9,
              childAspectRatio: count == 4
                  ? 1.65
                  : count == 3
                  ? 1.55
                  : 2.15,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: metricItems,
            );
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final pointsChart = TdpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Pontos por corrida'),
                  const SizedBox(height: 13),
                  SizedBox(
                    height: 220,
                    child: _PilotPointsChart(
                      snapshot: snapshot,
                      driver: driver,
                    ),
                  ),
                ],
              ),
            );
            final positionChart = TdpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Evolução de posições'),
                  const SizedBox(height: 13),
                  SizedBox(
                    height: 220,
                    child: _PilotPositionChart(
                      snapshot: snapshot,
                      driver: driver,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'O eixo de posições é invertido: quanto mais alto o ponto, melhor a colocação.',
                    style: TextStyle(color: TdpColors.muted, fontSize: 9),
                  ),
                ],
              ),
            );
            if (constraints.maxWidth < 800) {
              return Column(
                children: [
                  pointsChart,
                  const SizedBox(height: 12),
                  positionChart,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: pointsChart),
                const SizedBox(width: 12),
                Expanded(child: positionChart),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        TdpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Resultados das corridas'),
              const SizedBox(height: 9),
              if (rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Este piloto ainda não possui resultados importados.',
                    style: TextStyle(color: TdpColors.muted, fontSize: 11),
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ETAPA')),
                      DataColumn(label: Text('DATA')),
                      DataColumn(label: Text('POSIÇÃO')),
                      DataColumn(label: Text('PONTOS')),
                      DataColumn(label: Text('MELHOR VOLTA')),
                    ],
                    rows: rows.map((row) {
                      final race = snapshot.raceById(row.raceId);
                      final hasBonus = snapshot.isBestLapWinner(row);
                      return DataRow(
                        cells: [
                          DataCell(Text(race?.name ?? '—')),
                          DataCell(Text(race?.raceDate ?? '—')),
                          DataCell(Text('${row.position}º')),
                          DataCell(
                            Text(
                              snapshot.pointsForResult(row).toStringAsFixed(0) +
                                  (hasBonus ? ' ★' : ''),
                              style: TextStyle(
                                color: hasBonus
                                    ? TdpColors.amber
                                    : TdpColors.accent,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          DataCell(Text(formatLapTime(row.bestLapMs))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _changePhoto(Driver driver) async {
    final files = await FilePicker.pickFiles(
      type: FileType.image,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
    );
    if (!mounted || files.isEmpty || files.first.path == null) return;
    try {
      final path = await PhotoStorageService().saveDriverPhoto(
        pilotName: driver.name,
        sourcePath: files.first.path!,
      );
      await ref.read(raceRepositoryProvider).updateDriverPhoto(driver.id, path);
      ref.invalidate(appSnapshotProvider);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao atualizar foto: $error')),
        );
      }
    }
  }

  Future<void> _addDriver(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cadastrar piloto'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome do piloto'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Cadastrar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    try {
      await ref.read(raceRepositoryProvider).createDriver(name);
      ref.invalidate(appSnapshotProvider);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível cadastrar: $error')),
        );
      }
    }
  }
}

DriverStanding? _standingFor(List<DriverStanding> standings, int driverId) {
  for (final standing in standings) {
    if (standing.driver.id == driverId) return standing;
  }
  return null;
}

RaceResult? _resultForRace(AppSnapshot snapshot, int raceId, int driverId) {
  for (final result in snapshot.results) {
    if (result.raceId == raceId && result.driverId == driverId) return result;
  }
  return null;
}

class _HeroMini extends StatelessWidget {
  const _HeroMini({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 76),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: .24),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: TdpColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: TdpColors.muted,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: .8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );
}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: TdpColors.accent, size: 17),
        const SizedBox(height: 7),
        Text(
          label,
          style: const TextStyle(
            color: TdpColors.muted,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: .6,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );
}

class _PilotPointsChart extends StatelessWidget {
  const _PilotPointsChart({required this.snapshot, required this.driver});
  final AppSnapshot snapshot;
  final Driver driver;

  @override
  Widget build(BuildContext context) {
    if (snapshot.races.isEmpty)
      return const Center(child: Text('Sem etapas cadastradas.'));
    final bars = <BarChartGroupData>[];
    for (var i = 0; i < snapshot.races.length; i++) {
      final race = snapshot.races[i];
      final result = _resultForRace(snapshot, race.id, driver.id);
      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: result == null ? 0 : snapshot.pointsForResult(result),
              color: TdpColors.accent,
              width: 19,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(5),
              ),
            ),
          ],
        ),
      );
    }
    final maxPoints = bars.fold<double>(
      0,
      (maxValue, group) => math.max(maxValue, group.barRods.first.toY),
    );
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: math.max(4.0, maxPoints + 3).toDouble(),
        barGroups: bars,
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
              reservedSize: 28,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: const TextStyle(color: TdpColors.muted, fontSize: 9),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= snapshot.races.length)
                  return const SizedBox.shrink();
                final name = snapshot.races[index].name;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    name.length > 10 ? name.substring(0, 10) : name,
                    style: const TextStyle(color: TdpColors.muted, fontSize: 8),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PilotPositionChart extends StatelessWidget {
  const _PilotPositionChart({required this.snapshot, required this.driver});
  final AppSnapshot snapshot;
  final Driver driver;

  @override
  Widget build(BuildContext context) {
    if (snapshot.races.isEmpty)
      return const Center(child: Text('Sem etapas cadastradas.'));
    final maxPosition = math.max(
      6,
      snapshot.results
          .map((row) => row.position)
          .fold<int>(1, (a, b) => a > b ? a : b),
    );
    final spots = <FlSpot>[];
    for (var i = 0; i < snapshot.races.length; i++) {
      final race = snapshot.races[i];
      final result = _resultForRace(snapshot, race.id, driver.id);
      if (result != null) {
        spots.add(
          FlSpot(i.toDouble(), (maxPosition + 1 - result.position).toDouble()),
        );
      }
    }
    if (spots.isEmpty)
      return const Center(child: Text('Sem posições registradas.'));
    return LineChart(
      LineChartData(
        minY: 1,
        maxY: maxPosition.toDouble(),
        minX: 0,
        maxX: math.max(1, snapshot.races.length - 1).toDouble(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: TdpColors.border, strokeWidth: .7),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: TdpColors.cyan,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: false),
          ),
        ],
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
              interval: 1,
              getTitlesWidget: (value, meta) {
                final position = maxPosition + 1 - value.toInt();
                if (position < 1 || position > maxPosition)
                  return const SizedBox.shrink();
                return Text(
                  '${position}º',
                  style: const TextStyle(color: TdpColors.muted, fontSize: 9),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= snapshot.races.length)
                  return const SizedBox.shrink();
                final name = snapshot.races[index].name;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    name.length > 10 ? name.substring(0, 10) : name,
                    style: const TextStyle(color: TdpColors.muted, fontSize: 8),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
