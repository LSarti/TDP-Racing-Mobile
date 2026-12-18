import 'package:material_ui/material_ui.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';

class HowPage extends StatelessWidget {
  const HowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            eyebrow: '07 / Model guide',
            title: 'Como funciona',
            subtitle: 'Entenda a pontuação, os indicadores e a diferença entre as duas simulações do campeonato.',
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 1100
                  ? 3
                  : constraints.maxWidth > 700
                  ? 2
                  : 1;
              final cards = <Widget>[
                _GuideCard(
                  number: '01',
                  title: 'Pontuação real',
                  icon: Icons.emoji_events_rounded,
                  body: 'A classificação utiliza os pontos conquistados nas etapas importadas. As simulações nunca alteram os resultados reais.',
                  child: Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: championshipPoints.entries
                        .map(
                          (entry) => _MiniScore(
                            label: '${entry.key}º',
                            value: '${entry.value.toInt()} pts',
                          ),
                        )
                        .toList(),
                  ),
                ),
                _GuideCard(
                  number: '02',
                  title: 'Bônus de melhor volta',
                  icon: Icons.timer_rounded,
                  body: 'O piloto com a volta válida mais rápida de cada etapa recebe +1 ponto. O bônus é considerado na classificação, nos perfis e nas duas simulações.',
                ),
                _GuideCard(
                  number: '03',
                  title: 'Nova simulação',
                  icon: Icons.auto_graph_rounded,
                  body: 'O modelo atual reproduz o dashboard COPA TDP: normaliza a posição pelo tamanho do grid, pondera etapas recentes, suaviza médias e desvios pelo Prior, calcula participação futura e modela melhor volta separadamente. São 200.000 campeonatos simulados.',
                  tags: const [
                    '200.000 simulações',
                    'Prior 1–3',
                    'Recência',
                    'Melhor volta',
                  ],
                ),
                _GuideCard(
                  number: '04',
                  title: 'Simulação clássica',
                  icon: Icons.history_rounded,
                  body: 'O modelo anterior usa Bootstrap: sorteia, com reposição, resultados de pontos do próprio histórico do piloto para cada etapa futura. A presença é estimada pela frequência histórica. Não usa normalização do grid, Prior nem peso de recência.',
                  tags: const [
                    '20.000 simulações',
                    'Bootstrap',
                    'Histórico individual',
                  ],
                ),
                _GuideCard(
                  number: '05',
                  title: 'Chance de título',
                  icon: Icons.percent_rounded,
                  body: 'Cada campeonato simulado é ordenado pelos pontos finais. Quando dois ou mais pilotos terminam empatados na liderança, a chance de título daquele resultado é dividida igualmente entre eles.',
                ),
                _GuideCard(
                  number: '06',
                  title: 'Dados e importação',
                  icon: Icons.storage_rounded,
                  body: 'O banco SQLite é local. As planilhas são revisadas antes de gravar, os resultados duplicados por etapa/piloto são bloqueados e as configurações podem ser salvas em backup JSON.',
                ),
              ];
              return GridView.count(
                crossAxisCount: columns,
                crossAxisSpacing: 13,
                mainAxisSpacing: 13,
                childAspectRatio: columns == 3
                    ? 1.08
                    : columns == 2
                    ? 1.22
                    : 1.45,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: cards,
              );
            },
          ),
          const SizedBox(height: 14),
          TdpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Como interpretar a projeção'),
                const SizedBox(height: 9),
                const Text(
                  'A probabilidade de título é uma estimativa condicionada aos dados cadastrados e às premissas de cada modelo. Ela não é uma garantia do resultado real. Compare a nova simulação e a clássica para entender o quanto a conclusão depende do modelo estatístico escolhido.',
                  style: TextStyle(
                    color: TdpColors.muted,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.number,
    required this.title,
    required this.icon,
    required this.body,
    this.child,
    this.tags = const [],
  });

  final String number;
  final String title;
  final IconData icon;
  final String body;
  final Widget? child;
  final List<String> tags;

  @override
  Widget build(BuildContext context) => TdpCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              number,
              style: const TextStyle(
                color: TdpColors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            Icon(icon, color: TdpColors.accent, size: 19),
          ],
        ),
        const SizedBox(height: 11),
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Text(
            body,
            style: const TextStyle(
              color: TdpColors.muted,
              fontSize: 10,
              height: 1.55,
            ),
          ),
        ),
        if (child != null) ...[const SizedBox(height: 9), child!],
        if (tags.isNotEmpty)
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: tags
                .map((tag) => _MiniScore(label: tag, value: ''))
                .toList(),
          ),
      ],
    ),
  );
}

class _MiniScore extends StatelessWidget {
  const _MiniScore({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: TdpColors.surfaceRaised,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: TdpColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: TdpColors.muted,
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (value.isNotEmpty) ...[
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(
              color: TdpColors.text,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ],
    ),
  );
}
