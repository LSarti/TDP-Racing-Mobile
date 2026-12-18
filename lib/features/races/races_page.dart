import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/driver_avatar.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/core/widgets/track_map_image.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_models.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';

class RacesPage extends ConsumerStatefulWidget {
  const RacesPage({super.key});

  @override
  ConsumerState<RacesPage> createState() => _RacesPageState();
}

class _RacesPageState extends ConsumerState<RacesPage> {
  int? _selectedRaceId;

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(appSnapshotProvider);
    return snapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Erro ao carregar as etapas: $error')),
      data: (data) {
        if (data.races.isEmpty) {
          return const Center(child: Text('Nenhuma corrida cadastrada.'));
        }

        final selected =
            data.raceById(_selectedRaceId ?? data.races.last.id) ??
            data.races.last;
        final results = data.resultsForRace(selected.id);

        return LayoutBuilder(
          builder: (context, constraints) {
            final mobile = constraints.maxWidth < 760;

            if (mobile) {
              // One scrollable page on phones avoids nested/fixed-height
              // scroll areas competing for vertical gestures.
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const PageHeader(
                      eyebrow: '04 / Race sessions',
                      title: 'Corridas',
                      subtitle:
                          'Escolha uma etapa para ver o mapa, os participantes e os resultados.',
                    ),
                    TdpCard(
                      padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SELECIONE A ETAPA',
                            style: TextStyle(
                              color: TdpColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 9),
                          DropdownButtonFormField<int>(
                            initialValue: selected.id,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.flag_rounded),
                              hintText: 'Escolha uma corrida',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 12,
                              ),
                            ),
                            items: data.races.map((race) {
                              final count = data.resultsForRace(race.id).length;
                              return DropdownMenuItem<int>(
                                value: race.id,
                                child: Text(
                                  '\${race.name}  •  $count resultados',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (raceId) {
                              if (raceId != null) {
                                setState(() => _selectedRaceId = raceId);
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\${selected.venue}  •  \${selected.raceDate ?? 'Data não informada'}',
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _RaceDetail(
                      snapshot: data,
                      race: selected,
                      results: results,
                      scrollable: false,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }

            final raceList = TdpCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(5, 3, 5, 12),
                    child: Text(
                      'ETAPAS CADASTRADAS',
                      style: TextStyle(
                        color: TdpColors.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: data.races.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final race = data.races[index];
                        final active = race.id == selected.id;
                        final count = data.resultsForRace(race.id).length;
                        return InkWell(
                          onTap: () =>
                              setState(() => _selectedRaceId = race.id),
                          borderRadius: BorderRadius.circular(13),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: active
                                  ? TdpColors.accent.withValues(alpha: .11)
                                  : TdpColors.background,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: active
                                    ? TdpColors.accent.withValues(alpha: .55)
                                    : TdpColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 37,
                                  height: 37,
                                  decoration: BoxDecoration(
                                    color: TdpColors.surfaceRaised,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    race.trackCode == 'dreamcar'
                                        ? Icons.route_rounded
                                        : Icons.flag_rounded,
                                    color: active
                                        ? TdpColors.accent
                                        : TdpColors.muted,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        race.name,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '\${race.venue} • $count resultados',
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
                                    Icons.radio_button_checked_rounded,
                                    size: 17,
                                    color: TdpColors.accent,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(
                  eyebrow: '04 / Race sessions',
                  title: 'Corridas',
                  subtitle:
                      'Selecione uma etapa para consultar o circuito e os resultados.',
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: 270, child: raceList),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _RaceDetail(
                          snapshot: data,
                          race: selected,
                          results: results,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _RaceDetail extends StatelessWidget {
  const _RaceDetail({
    required this.snapshot,
    required this.race,
    required this.results,
    this.scrollable = true,
  });
  final AppSnapshot snapshot;
  final Race race;
  final List<RaceResult> results;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final isDream = race.trackCode == 'dreamcar';
    final trackAsset = _trackAsset(race.trackCode);
    final trackLabel = _trackLabel(race.trackCode);
    final leader = results.isEmpty ? null : results.first;
    final winner = leader == null ? null : snapshot.driverById(leader.driverId);
    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TdpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            race.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${race.venue}  •  ${race.raceDate ?? 'Data não informada'}',
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _InfoChip(trackLabel, color: TdpColors.accent),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 620;
                    final map = Container(
                      height: wide ? 310 : 230,
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF080D10),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: TdpColors.border),
                      ),
                      child: TrackMapImage(
                        snapshot: snapshot,
                        race: race,
                        fallbackAsset: trackAsset,
                        fit: BoxFit.contain,
                      ),
                    );
                    final info = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MAPA DA PISTA',
                          style: TextStyle(
                            color: TdpColors.accent,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          isDream
                              ? 'Dream Car'
                              : 'Kartódromo Granja Viana • $trackLabel',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isDream
                              ? 'Traçado simplificado de referência, conforme a imagem aprovada.'
                              : 'Traçado oficial selecionado para esta etapa. Confirme a metragem com o kartódromo quando necessário.',
                          style: const TextStyle(
                            color: TdpColors.muted,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow(
                          label: 'Participantes',
                          value: '${results.length}',
                        ),
                        _InfoRow(label: 'Vencedor', value: winner?.name ?? '—'),
                        _InfoRow(
                          label: 'Melhor volta',
                          value: formatLapTime(
                            results
                                .map((row) => row.bestLapMs)
                                .whereType<int>()
                                .fold<int?>(
                                  null,
                                  (best, value) => best == null || value < best
                                      ? value
                                      : best,
                                ),
                          ),
                        ),
                      ],
                    );
                    return wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: map),
                              const SizedBox(width: 17),
                              Expanded(flex: 4, child: info),
                            ],
                          )
                        : Column(
                            children: [map, const SizedBox(height: 15), info],
                          );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TdpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RESULTADOS DA ETAPA',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                const SizedBox(height: 10),
                if (results.isEmpty)
                  const Text(
                    'Nenhum resultado cadastrado para esta etapa.',
                    style: TextStyle(color: TdpColors.muted),
                  )
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('POS.')),
                        DataColumn(label: Text('PILOTO')),
                        DataColumn(label: Text('PONTOS')),
                        DataColumn(label: Text('MELHOR VOLTA')),
                      ],
                      rows: results.asMap().entries.map((entry) {
                        final result = entry.value;
                        final driver = snapshot.driverById(result.driverId);
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                '${result.position}º',
                                style: TextStyle(
                                  color: entry.key == 0
                                      ? TdpColors.lime
                                      : TdpColors.text,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (driver != null)
                                    DriverAvatar(driver: driver, size: 27),
                                  const SizedBox(width: 8),
                                  Text(driver?.name ?? '—'),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                snapshot
                                    .pointsForResult(result)
                                    .toStringAsFixed(0),
                                style: const TextStyle(
                                  color: TdpColors.accent,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            DataCell(Text(formatLapTime(result.bestLapMs))),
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
    return scrollable
        ? SingleChildScrollView(child: content)
        : content;
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.label, {required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: color.withValues(alpha: .35)),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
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
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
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

String _trackLabel(String trackCode) => switch (trackCode.toLowerCase()) {
  'dreamcar' => 'DREAM CAR',
  'kgv_111' => 'KGV 111',
  'kgv_115' => 'KGV 115',
  'kgv_145' => 'KGV 145',
  _ => 'KGV 113',
};
