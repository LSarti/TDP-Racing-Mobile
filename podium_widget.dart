import 'package:material_ui/material_ui.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/driver_avatar.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class PodiumWidget extends StatefulWidget {
  const PodiumWidget({
    super.key,
    required this.standings,
    this.compact = false,
  });

  final List<DriverStanding> standings;
  final bool compact;

  @override
  State<PodiumWidget> createState() => _PodiumWidgetState();
}

class _PodiumWidgetState extends State<PodiumWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.standings.isEmpty)
      return const Center(child: Text('Ainda não existem resultados.'));
    final top = widget.standings.take(3).toList();
    final order = <int>[1, 0, 2].where((index) => index < top.length).toList();
    const colors = <int, Color>{
      0: Color(0xFFFFD65A),
      1: Color(0xFFC8D9EA),
      2: Color(0xFFFFA06D),
    };
    final heights = <int, double>{
      0: widget.compact ? 68 : 122,
      1: widget.compact ? 50 : 96,
      2: widget.compact ? 42 : 78,
    };
    const labels = <int, String>{0: '1º', 1: '2º', 2: '3º'};
    return SizedBox(
      height: widget.compact ? 202 : 300,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: order.map((index) {
          final item = top[index];
          final accent = colors[index]!;
          return Expanded(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(item.driver.id),
              tween: Tween(begin: .72, end: 1),
              duration: Duration(milliseconds: 580 + index * 145),
              curve: Curves.easeOutBack,
              builder: (context, value, child) => Transform.translate(
                offset: Offset(0, (1 - value) * 24),
                child: Transform.scale(
                  scale: value,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, index == 0 ? -2.5 * _pulse.value : 0),
                      child: Icon(
                        index == 0
                            ? Icons.emoji_events_rounded
                            : Icons.military_tech_rounded,
                        color: accent,
                        size: widget.compact ? 21 : 29,
                        shadows: [
                          Shadow(
                            color: accent.withValues(
                              alpha: .55 + .25 * _pulse.value,
                            ),
                            blurRadius: 12 + 8 * _pulse.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: widget.compact ? 4 : 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: accent,
                        width: index == 0 ? 2.4 : 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(
                            alpha: index == 0 ? .28 : .16,
                          ),
                          blurRadius: index == 0 ? 20 : 12,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: DriverAvatar(
                        driver: item.driver,
                        size: widget.compact
                            ? (index == 0 ? 48 : 40)
                            : (index == 0 ? 62 : 54),
                      ),
                    ),
                  ),
                  SizedBox(height: widget.compact ? 4 : 7),
                  Text(
                    item.driver.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: widget.compact ? 10 : 12,
                      fontWeight: FontWeight.w900,
                      color: TdpColors.text,
                    ),
                  ),
                  Text(
                    '${item.points.toStringAsFixed(0)} pts',
                    style: TextStyle(
                      color: accent,
                      fontSize: widget.compact ? 10 : 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: widget.compact ? 6 : 9),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) {
                      final glow = index == 0
                          ? .18 + .16 * _pulse.value
                          : .08 + .05 * _pulse.value;
                      return Container(
                        width: double.infinity,
                        height: heights[index],
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              accent.withValues(alpha: index == 0 ? .72 : .48),
                              accent.withValues(alpha: .12),
                            ],
                          ),
                          border: Border.all(
                            color: accent.withValues(alpha: .92),
                            width: index == 0 ? 1.7 : 1.2,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(13),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: glow),
                              blurRadius: 15 + 10 * _pulse.value,
                              spreadRadius: index == 0 ? 1 : 0,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (index == 0)
                              Icon(
                                Icons.workspace_premium_rounded,
                                color: const Color(0xFFFFF1B5),
                                size: widget.compact ? 16 : 22,
                              ),
                            Text(
                              labels[index]!,
                              style: TextStyle(
                                fontSize: widget.compact ? 22 : 34,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFFFFBF3),
                                shadows: [
                                  Shadow(
                                    color: accent.withValues(alpha: .65),
                                    blurRadius: 9,
                                  ),
                                ],
                              ),
                            ),
                            if (widget.compact)
                              Text(
                                index == 0
                                    ? 'CAMPEÃO'
                                    : index == 1
                                    ? 'VICE'
                                    : '3º LUGAR',
                                style: const TextStyle(
                                  fontSize: 7,
                                  letterSpacing: .7,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFEAE2F4),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
