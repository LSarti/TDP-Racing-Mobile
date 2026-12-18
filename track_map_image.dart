import 'package:material_ui/material_ui.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class TrackMapImage extends StatelessWidget {
  const TrackMapImage({
    super.key,
    required this.snapshot,
    required this.race,
    required this.fallbackAsset,
    this.fit = BoxFit.contain,
  });

  final AppSnapshot snapshot;
  final Race race;
  final String fallbackAsset;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final remote = snapshot.trackImages[race.trackCode];
    if (remote != null &&
        (remote.startsWith('https://') || remote.startsWith('http://'))) {
      return Image.network(
        remote,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        },
      );
    }
    return Image.asset(
      fallbackAsset,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() => const Center(
    child: Icon(Icons.route_rounded, size: 48, color: TdpColors.accent),
  );
}
