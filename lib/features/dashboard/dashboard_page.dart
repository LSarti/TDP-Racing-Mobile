import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/driver_avatar.dart';
import 'package:tdp_racing_next/core/widgets/podium_widget.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/core/widgets/track_map_image.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(appSnapshotProvider);
    return snapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Erro ao carregar campeonato: $error')),
      data: (data) {
        final standings = data.standings;
        final latestRace = data.races.isNotEmpty ? data.races.last : null;
        final latestResults = latestRace == null
            ? <RaceResult>[]
            : data.resultsForRace(latestRace.id);
        final latestBestLaps =
            latestResults
                .where((row) => row.bestLapMs != null && row.bestLapMs! > 0)
                .toList()
              ..sort((a, b) => a.bestLapMs!.compareTo(b.bestLapMs!));
        final latestBestLap = latestBestLaps.isEmpty
            ? null
            : latestBestLaps.first;
        final latestWinner = latestResults.isNotEmpty
            ? latestResults.first
            : null;
        final Driver? winnerDriver = latestWinner == null
            ? null
            : data.driverById(latestWinner.driverId);
        return LayoutBuilder(
          builder: (context, constraints) {
            // The dashboard is also used inside scrollable desktop shells. If an
            // ancestor ever supplies an unbounded width, fall back to the viewport
            // instead of allowing the entire dashboard to collapse to intrinsic size.
            final pageWidth = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;
            final wide = pageWidth >= 1280;
            final medium = pageWidth >= 860;
            return SizedBox(
              key: const ValueKey('dashboard-page-root'),
              width: pageWidth,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _DashboardEyebrow(),
                    const SizedBox(height: 18),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 6,
                            child: SizedBox(
                              height: 260,
                              child: _TopThreeCard(
                                standings: standings,
                                onOpen: () => context.go('/standings'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 3,
                            child: SizedBox(
                              height: 260,
                              child: _ChampionshipCard(
                                drivers: data.drivers.length,
                                stages: data.races.length,
                                records: data.results.length,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 8,
                            child: SizedBox(
                              height: 260,
                              child: _HeroCard(
                                latestRace: latestRace?.name,
                                onOpen: () => context.go('/standings'),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          SizedBox(
                            height: 350,
                            child: _TopThreeCard(
                              standings: standings,
                              onOpen: () => context.go('/standings'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (medium)
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 220,
                                    child: _ChampionshipCard(
                                      drivers: data.drivers.length,
                                      stages: data.races.length,
                                      records: data.results.length,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: SizedBox(
                                    height: 220,
                                    child: _HeroCard(
                                      latestRace: latestRace?.name,
                                      onOpen: () => context.go('/standings'),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            SizedBox(
                              height: 185,
                              child: _ChampionshipCard(
                                drivers: data.drivers.length,
                                stages: data.races.length,
                                records: data.results.length,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 250,
                              child: _HeroCard(
                                latestRace: latestRace?.name,
                                onOpen: () => context.go('/standings'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    const SizedBox(height: 15),
                    if (medium)
                      SizedBox(
                        height: 370,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 10,
                              child: _EvolutionCard(snapshot: data),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 10,
                              child: _LatestRaceCard(
                                snapshot: data,
                                race: latestRace,
                                results: latestResults,
                                winner: winnerDriver,
                                bestLap: latestBestLap,
                                onOpen: () => context.go('/races'),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: [
                          SizedBox(
                            height: 340,
                            child: _EvolutionCard(snapshot: data),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 520,
                            child: _LatestRaceCard(
                              snapshot: data,
                              race: latestRace,
                              results: latestResults,
                              winner: winnerDriver,
                              bestLap: latestBestLap,
                              onOpen: () => context.go('/races'),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 15),
                    if (medium)
                      SizedBox(
                        height: 300,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 11,
                              child: _StandingsCard(
                                snapshot: data,
                                onOpen: () => context.go('/standings'),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 9,
                              child: _SummaryCard(
                                snapshot: data,
                                onOpenRaces: () => context.go('/races'),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: [
                          SizedBox(
                            height: 300,
                            child: _StandingsCard(
                              snapshot: data,
                              onOpen: () => context.go('/standings'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 270,
                            child: _SummaryCard(
                              snapshot: data,
                              onOpenRaces: () => context.go('/races'),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'TDP RACING  •  Dados locais, importação e mapas de pista',
                        style: TextStyle(
                          color: TdpColors.muted.withValues(alpha: .72),
                          fontSize: 10,
                          letterSpacing: .25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DashboardEyebrow extends StatelessWidget {
  const _DashboardEyebrow();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 440;
      return Row(
        children: [
          Expanded(
            child: Text(
              'TDP RACING  /  PERFORMANCE CENTER',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFFC5A5FF),
                fontWeight: FontWeight.w900,
                letterSpacing: compact ? 1.15 : 1.8,
                fontSize: compact ? 9 : 10,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 7 : 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: TdpColors.lime.withValues(alpha: .08),
              border: Border.all(color: TdpColors.lime.withValues(alpha: .25)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, color: TdpColors.lime, size: 6),
                const SizedBox(width: 6),
                Text(
                  compact ? 'ONLINE' : 'PAINEL ATUALIZADO',
                  style: TextStyle(
                    color: TdpColors.lime,
                    fontSize: compact ? 7 : 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .65,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _TopThreeCard extends StatelessWidget {
  const _TopThreeCard({required this.standings, required this.onOpen});
  final List<DriverStanding> standings;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final narrow = constraints.maxWidth < 440;
      return TdpCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF191321), Color(0xFF110F18), Color(0xFF17111D)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (narrow) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HeaderIcon(icon: Icons.emoji_events_rounded),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Top 3 do campeonato',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Pontuação acumulada • temporada 2025 / 2026',
                          maxLines: 2,
                          style: TextStyle(
                            color: TdpColors.muted,
                            fontSize: 9,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onOpen,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    minimumSize: const Size(0, 30),
                  ),
                  child: const Text('Ver classificação'),
                ),
              ),
            ] else
              Row(
                children: [
                  const _HeaderIcon(icon: Icons.emoji_events_rounded),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Top 3 do campeonato',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Pontuação acumulada  •  temporada 2025 / 2026',
                          style: TextStyle(
                            color: TdpColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: onOpen,
                    child: const Text('Ver classificação'),
                  ),
                ],
              ),
            SizedBox(height: narrow ? 1 : 4),
            Expanded(
              child: PodiumWidget(
                standings: standings.take(3).toList(),
                compact: true,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ChampionshipCard extends StatelessWidget {
  const _ChampionshipCard({
    required this.drivers,
    required this.stages,
    required this.records,
  });
  final int drivers;
  final int stages;
  final int records;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _HeaderIcon(icon: Icons.groups_rounded),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Campeonato',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
            const _StatusPill(label: 'ATUALIZADO'),
          ],
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _BigStat(
              value: '$drivers',
              label: 'PILOTOS',
              color: TdpColors.accent,
            ),
            Container(
              width: 1,
              height: 53,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              color: TdpColors.border,
            ),
            _BigStat(value: '$stages', label: 'ETAPAS', color: TdpColors.cyan),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: TdpColors.surfaceRaised.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.table_rows_rounded,
                size: 14,
                color: TdpColors.muted,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Resultados registrados',
                  style: TextStyle(color: TdpColors.muted, fontSize: 10),
                ),
              ),
              Text(
                '$records',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.latestRace, required this.onOpen});
  final String? latestRace;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF281A3B), Color(0xFF171121), Color(0xFF0E0C15)],
            ),
          ),
        ),
        Positioned(
          right: -35,
          top: -45,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: TdpColors.accent.withValues(alpha: .12),
              ),
              boxShadow: [
                BoxShadow(
                  color: TdpColors.accent.withValues(alpha: .09),
                  blurRadius: 70,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 10,
          child: Icon(
            Icons.sports_motorsports_rounded,
            size: 132,
            color: TdpColors.accent.withValues(alpha: .14),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  TdpColors.accent,
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 19, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TDP RACING  •  PERFORMANCE CENTER',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFFD3B8FF),
                  fontSize: 9,
                  letterSpacing: 1.35,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'TDP '),
                    TextSpan(
                      text: 'RACING',
                      style: TextStyle(
                        color: TdpColors.accent,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 31,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.1,
                ),
              ),
              const SizedBox(height: 8),
              const ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 310),
                child: Text(
                  'Dados, desempenho e história do campeonato em um só lugar.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFFD5CCDF),
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                  label: const Text('Explorar campeonato'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    minimumSize: const Size(0, 39),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    size: 12,
                    color: TdpColors.accent,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      latestRace == null
                          ? 'AGUARDANDO PRIMEIRA ETAPA'
                          : 'ÚLTIMA ETAPA  •  ${latestRace!.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: TdpColors.muted,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .7,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EvolutionCard extends StatelessWidget {
  const _EvolutionCard({required this.snapshot});
  final AppSnapshot snapshot;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.fromLTRB(17, 15, 17, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _HeaderIcon(icon: Icons.show_chart_rounded),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Evolução da pontuação',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
            const _StatusPill(label: 'TOP 5 PILOTOS'),
          ],
        ),
        const Divider(height: 28),
        Expanded(child: _PointsChart(snapshot: snapshot)),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Fonte: resultados carregados no campeonato',
              style: TextStyle(
                color: TdpColors.muted.withValues(alpha: .8),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _LatestRaceCard extends StatelessWidget {
  const _LatestRaceCard({
    required this.snapshot,
    required this.race,
    required this.results,
    required this.winner,
    required this.bestLap,
    required this.onOpen,
  });
  final AppSnapshot snapshot;
  final Race? race;
  final List<RaceResult> results;
  final Driver? winner;
  final RaceResult? bestLap;
  final VoidCallback onOpen;

  Widget _winnerPanel({bool compact = false}) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(compact ? 10 : 12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF281D39), Color(0xFF1B1426)],
      ),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: TdpColors.accent.withValues(alpha: .25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VENCEDOR DA ETAPA',
          style: TextStyle(
            color: TdpColors.muted,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: .9,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          winner?.name ?? 'Sem vencedor',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: TdpColors.accent,
            fontSize: compact ? 17 : 19,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );

  Widget _trackMap() => ClipRRect(
    borderRadius: BorderRadius.circular(11),
    child: Container(
      height: 118,
      width: double.infinity,
      color: const Color(0xFF0A0910),
      child: race == null
          ? const Icon(
              Icons.route_rounded,
              size: 62,
              color: TdpColors.accent,
            )
          : TrackMapImage(
              snapshot: snapshot,
              race: race!,
              fallbackAsset: _trackAsset(race!.trackCode),
              fit: BoxFit.contain,
            ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bestLapDriver = bestLap?.driverId;
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobile = constraints.maxWidth < 520;
        final heading = Row(
          children: [
            const _HeaderIcon(icon: Icons.timer_rounded),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Última corrida',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        );
        final action = OutlinedButton(
          onPressed: onOpen,
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            minimumSize: const Size(0, 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Ver resultado completo'),
        );

        if (mobile) {
          return TdpCard(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                const SizedBox(height: 7),
                Align(alignment: Alignment.centerRight, child: action),
                const SizedBox(height: 10),
                if (race == null)
                  const Expanded(
                    child: Center(child: Text('Nenhuma etapa registrada')),
                  )
                else ...[
                  Row(
                    children: [
                      const _MiniTag('KGV'),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              race!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              race!.raceDate ?? 'Última etapa registrada',
                              style: const TextStyle(
                                color: TdpColors.muted,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _winnerPanel(compact: true),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoLine(
                          label: 'Melhor volta',
                          value: bestLap?.bestLap ?? 'Sem tempo',
                          accent: TdpColors.amber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoLine(
                          label: 'Resultados',
                          value: '${results.length} pilotos',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'MAPA DA PISTA',
                    style: TextStyle(
                      color: TdpColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _trackMap(),
                  const SizedBox(height: 6),
                  Text(
                    race == null
                        ? 'Aguardando cadastro'
                        : '${race!.venue}  •  ${race!.trackLengthMeters == null ? 'Mapa oficial' : '${race!.trackLengthMeters} m'}',
                    style: const TextStyle(
                      color: TdpColors.muted,
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: results.take(3).map((result) {
                      final isBest = result.driverId == bestLapDriver;
                      return _MiniTag(
                        '${result.position}º  ${isBest ? '★ ' : ''}P${result.position}',
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          );
        }

        return TdpCard(
          padding: const EdgeInsets.fromLTRB(17, 15, 17, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Expanded(child: heading), action]),
              const SizedBox(height: 14),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 9,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (race == null) ...[
                            const Spacer(),
                            const Center(child: Text('Nenhuma etapa registrada')),
                            const Spacer(),
                          ] else ...[
                            Row(
                              children: [
                                const _MiniTag('KGV'),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        race!.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        race!.raceDate ?? 'Última etapa registrada',
                                        style: const TextStyle(
                                          color: TdpColors.muted,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _winnerPanel(),
                            const SizedBox(height: 9),
                            _InfoLine(
                              label: 'Melhor volta',
                              value: bestLap?.bestLap ?? 'Sem tempo',
                              accent: TdpColors.amber,
                            ),
                            _InfoLine(
                              label: 'Resultados',
                              value: '${results.length} pilotos',
                            ),
                            const Spacer(),
                            Wrap(
                              spacing: 6,
                              runSpacing: 5,
                              children: results.take(3).map((result) {
                                final isBest = result.driverId == bestLapDriver;
                                return _MiniTag(
                                  '${result.position}º  ${isBest ? '★ ' : ''}P${result.position}',
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 13),
                    Container(width: 1, color: TdpColors.border),
                    const SizedBox(width: 13),
                    Expanded(
                      flex: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MAPA DA PISTA',
                            style: TextStyle(
                              color: TdpColors.muted,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(child: _trackMap()),
                          const SizedBox(height: 7),
                          Text(
                            race == null
                                ? 'Aguardando cadastro'
                                : '${race!.venue}  •  ${race!.trackLengthMeters == null ? 'Mapa oficial' : '${race!.trackLengthMeters} m'}',
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StandingsCard extends StatelessWidget {
  const _StandingsCard({required this.snapshot, required this.onOpen});
  final AppSnapshot snapshot;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.fromLTRB(17, 15, 17, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 390;
            final heading = Row(
              children: [
                const _HeaderIcon(icon: Icons.format_list_numbered_rounded),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Classificação do campeonato',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            );
            final action = OutlinedButton(
              onPressed: onOpen,
              child: const Text('Classificação completa'),
            );
            if (!compact) return Row(children: [Expanded(child: heading), action]);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerRight, child: action),
              ],
            );
          },
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: TdpColors.surfaceRaised,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              SizedBox(width: 38, child: Text('#', style: _tableHeaderStyle)),
              Expanded(
                flex: 5,
                child: Text('PILOTO', style: _tableHeaderStyle),
              ),
              Expanded(
                flex: 2,
                child: Text('PONTOS', style: _tableHeaderStyle),
              ),
              Expanded(
                flex: 2,
                child: Text('VITÓRIAS', style: _tableHeaderStyle),
              ),
              Expanded(
                flex: 2,
                child: Text('PÓDIOS', style: _tableHeaderStyle),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: snapshot.standings.isEmpty
              ? const Center(
                  child: Text(
                    'Importe resultados para formar a classificação.',
                  ),
                )
              : ListView.builder(
                  itemCount: snapshot.standings.length > 6
                      ? 6
                      : snapshot.standings.length,
                  itemBuilder: (context, index) {
                    final item = snapshot.standings[index];
                    final leading = index == 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: leading
                            ? const Color(0xFF282116)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 38,
                            child: Text(
                              '${index + 1}º',
                              style: TextStyle(
                                color: index == 0
                                    ? TdpColors.amber
                                    : TdpColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: Row(
                              children: [
                                DriverAvatar(driver: item.driver, size: 27),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    item.driver.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              item.points.toStringAsFixed(0),
                              style: TextStyle(
                                color: leading
                                    ? TdpColors.amber
                                    : TdpColors.text,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${item.wins}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: TdpColors.muted,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${item.podiums}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: TdpColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.snapshot, required this.onOpenRaces});
  final AppSnapshot snapshot;
  final VoidCallback onOpenRaces;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.fromLTRB(17, 15, 17, 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _HeaderIcon(icon: Icons.grid_view_rounded),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Resumo do campeonato',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
            const _StatusPill(label: 'DADOS DO PROJETO'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryMetric(
                value: '${snapshot.results.length}',
                label: 'RESULTADOS',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryMetric(
                value: '${snapshot.drivers.length}',
                label: 'PILOTOS',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryMetric(
                value: '${snapshot.races.length}',
                label: 'ETAPAS',
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Expanded(
          child: snapshot.races.isEmpty
              ? const Center(child: Text('Nenhuma etapa cadastrada.'))
              : ListView.separated(
                  itemCount: snapshot.races.length > 3
                      ? 3
                      : snapshot.races.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 7),
                  itemBuilder: (context, index) {
                    final race =
                        snapshot.races[snapshot.races.length - 1 - index];
                    final count = snapshot.resultsForRace(race.id).length;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF13101A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: TdpColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_rounded,
                            size: 15,
                            color: TdpColors.accent,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  race.name,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '$count resultados registrados',
                                  style: const TextStyle(
                                    color: TdpColors.muted,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: onOpenRaces,
                            child: const Text('Abrir sessão'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

class _PointsChart extends StatelessWidget {
  const _PointsChart({required this.snapshot});
  final AppSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final leaders = snapshot.standings.take(5).toList();
    if (leaders.isEmpty || snapshot.races.isEmpty)
      return const Center(child: Text('Sem dados para o gráfico.'));
    const colors = <Color>[
      Color(0xFFB57CFF),
      Color(0xFF73B9FF),
      Color(0xFFFF7EB6),
      Color(0xFF56D6B1),
      Color(0xFFFFD166),
    ];
    final lineBars = <LineChartBarData>[];
    for (var index = 0; index < leaders.length; index++) {
      final standing = leaders[index];
      var cumulative = 0.0;
      final spots = <FlSpot>[];
      for (var raceIndex = 0; raceIndex < snapshot.races.length; raceIndex++) {
        final race = snapshot.races[raceIndex];
        final row = snapshot.results.where(
          (result) =>
              result.raceId == race.id && result.driverId == standing.driver.id,
        );
        if (row.isNotEmpty) cumulative += snapshot.pointsForResult(row.first);
        spots.add(FlSpot(raceIndex.toDouble(), cumulative));
      }
      lineBars.add(
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: colors[index],
          barWidth: 3.3,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
              radius: 3,
              color: bar.color ?? TdpColors.accent,
              strokeWidth: 1.5,
              strokeColor: TdpColors.background,
            ),
          ),
          belowBarData: BarAreaData(show: false),
        ),
      );
    }
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: (leaders.first.points + 5).clamp(10, 100).toDouble(),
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
              reservedSize: 32,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: const TextStyle(color: TdpColors.muted, fontSize: 10),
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
                final label = snapshot.races[index].name;
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    label.length > 14 ? label.substring(0, 14) : label,
                    style: const TextStyle(color: TdpColors.muted, fontSize: 9),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: lineBars,
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 31,
    height: 31,
    decoration: BoxDecoration(
      color: TdpColors.accent.withValues(alpha: .11),
      border: Border.all(color: TdpColors.accent.withValues(alpha: .25)),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Icon(icon, color: TdpColors.accent, size: 16),
  );
}

class _BigStat extends StatelessWidget {
  const _BigStat({
    required this.value,
    required this.label,
    required this.color,
  });
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: 36,
          height: 1,
          fontWeight: FontWeight.w900,
          color: TdpColors.text,
          letterSpacing: -1.2,
        ),
      ),
      const SizedBox(height: 7),
      Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.1,
        ),
      ),
    ],
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: TdpColors.lime.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TdpColors.lime.withValues(alpha: .23)),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: TdpColors.lime,
        fontSize: 7,
        fontWeight: FontWeight.w900,
        letterSpacing: .7,
      ),
    ),
  );
}

const _tableHeaderStyle = TextStyle(
  color: TdpColors.muted,
  fontSize: 8,
  fontWeight: FontWeight.w900,
  letterSpacing: .8,
);

class _MiniTag extends StatelessWidget {
  const _MiniTag(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: TdpColors.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TdpColors.border),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: TdpColors.muted,
        fontSize: 8,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
    this.accent = TdpColors.text,
  });
  final String label;
  final String value;
  final Color accent;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: TdpColors.muted, fontSize: 10),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w900,
            fontSize: 10,
          ),
        ),
      ],
    ),
  );
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 7),
    decoration: BoxDecoration(
      color: const Color(0xFF15111D),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: TdpColors.border),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: TdpColors.text,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 7,
            fontWeight: FontWeight.w900,
            color: TdpColors.muted,
            letterSpacing: .7,
          ),
        ),
      ],
    ),
  );
}

String _trackAsset(String trackCode) => switch (trackCode.toLowerCase()) {
  'dreamcar' => 'assets/tracks/dreamcar.png',
  'kgv_111' => 'assets/tracks/kgv_111.png',
  'kgv_115' => 'assets/tracks/kgv_115.png',
  'kgv_145' => 'assets/tracks/kgv_145.png',
  _ => 'assets/tracks/kgv_113.png',
};
