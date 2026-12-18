import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/services/backup_service.dart';
import 'package:tdp_racing_next/core/services/github_export_service.dart';
import 'package:tdp_racing_next/core/services/photo_storage_service.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _busy = false;
  String? _status;

  Future<void> _perform(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(appSnapshotProvider);
      if (mounted) setState(() => _status = success);
    } catch (error) {
      if (mounted) setState(() => _status = 'Falha: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(raceRepositoryProvider);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            eyebrow: '07 / System control',
            title: 'Configurações',
            subtitle: 'Armazenamento local, backups, exportação e regras do campeonato.',
          ),
          if (_status != null) ...[
            TdpCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: TdpColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_status!, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 900;
              final actions = TdpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DADOS E PUBLICAÇÃO',
                      style: TextStyle(
                        color: TdpColors.accent,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _ActionRow(
                      icon: Icons.language_rounded,
                      title: 'Exportar para GitHub Pages',
                      description: 'Gera um index.html independente com resultados, fotos disponíveis e mapas incorporados.',
                      onPressed: _busy
                          ? null
                          : () => _perform(
                              () async {
                                final data = await ref.read(
                                  appSnapshotProvider.future,
                                );
                                await GitHubExportService().saveIndex(data);
                              },
                              'index.html exportado. Envie o arquivo para a raiz do GitHub Pages.',
                            ),
                    ),
                    const Divider(height: 24),
                    _ActionRow(
                      icon: Icons.backup_rounded,
                      title: 'Salvar backup completo',
                      description: 'Exporta dados do campeonato e fotos locais em um arquivo JSON.',
                      onPressed: _busy
                          ? null
                          : () => _perform(
                              () => BackupService(
                                repository,
                                PhotoStorageService(),
                              ).exportBackup(),
                              'Backup salvo.',
                            ),
                    ),
                    const Divider(height: 24),
                    _ActionRow(
                      icon: Icons.settings_backup_restore_rounded,
                      title: 'Restaurar backup',
                      description: 'Substitui os dados atuais pelo conteúdo do backup selecionado.',
                      onPressed: _busy
                          ? null
                          : () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Restaurar backup?'),
                                  content: const Text(
                                    'Os dados atuais serão substituídos. Faça um backup antes de continuar.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancelar'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Continuar'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true)
                                await _perform(
                                  () => BackupService(
                                    repository,
                                    PhotoStorageService(),
                                  ).restoreBackup(),
                                  'Backup restaurado.',
                                );
                            },
                    ),
                  ],
                ),
              );
              final rules = TdpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REGRAS DE PONTUAÇÃO',
                      style: TextStyle(
                        color: TdpColors.accent,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 13),
                    ...const <(String, String)>[
                      ('1º lugar', '10 pontos'),
                      ('2º lugar', '7 pontos'),
                      ('3º lugar', '5 pontos'),
                      ('4º lugar', '3 pontos'),
                      ('5º lugar', '2 pontos'),
                      ('6º lugar', '1 ponto'),
                    ].map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Text(
                              item.$2,
                              style: const TextStyle(
                                color: TdpColors.lime,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 25),
                    const Text(
                      'ARQUITETURA',
                      style: TextStyle(
                        color: TdpColors.accent,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Flutter Desktop + Dart • SQLite/Drift • Riverpod • GoRouter • FL Chart • excel_plus',
                      style: TextStyle(
                        color: TdpColors.muted,
                        fontSize: 11,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Interface renderizada nativamente pelo Flutter. Não utiliza WPF, WebView2 ou páginas HTML como tela do aplicativo.',
                      style: TextStyle(
                        color: TdpColors.muted,
                        fontSize: 11,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              );
              return stacked
                  ? Column(
                      children: [actions, const SizedBox(height: 14), rules],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: actions),
                        const SizedBox(width: 15),
                        Expanded(flex: 4, child: rules),
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
  });
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: TdpColors.surfaceRaised,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: TdpColors.accent, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(
                color: TdpColors.muted,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      IconButton(
        onPressed: onPressed,
        tooltip: 'Executar',
        icon: const Icon(Icons.arrow_forward_rounded, color: TdpColors.accent),
      ),
    ],
  );
}
