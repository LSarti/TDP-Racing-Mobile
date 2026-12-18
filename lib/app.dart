import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/app_router.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';

class TdpRacingApp extends ConsumerWidget {
  const TdpRacingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialization = ref.watch(appStartupProvider);
    return MaterialApp.router(
      title: 'TDP Racing',
      debugShowCheckedModeBanner: false,
      theme: buildTdpTheme(),
      routerConfig: appRouter,
      builder: (context, child) {
        return initialization.when(
          data: (_) => child ?? const SizedBox.shrink(),
          loading: () => const _StartupScreen(),
          error: (error, stack) => _StartupError(error: error),
        );
      },
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sports_motorsports_rounded,
            size: 54,
            color: TdpColors.accent,
          ),
          SizedBox(height: 14),
          Text(
            'TDP RACING',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 12),
          SizedBox(width: 160, child: LinearProgressIndicator(minHeight: 3)),
          SizedBox(height: 10),
          Text(
            'Preparando os dados do campeonato...',
            style: TextStyle(color: TdpColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: TdpColors.danger,
                  size: 38,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Não foi possível iniciar o TDP Racing',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: const TextStyle(color: TdpColors.muted),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Verifique a conexão, a configuração da fonte de dados e tente novamente.',
                  style: TextStyle(color: TdpColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
