import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';

class MobileSettingsPage extends ConsumerStatefulWidget {
  const MobileSettingsPage({super.key});

  @override
  ConsumerState<MobileSettingsPage> createState() =>
      _MobileSettingsPageState();
}

class _MobileSettingsPageState extends ConsumerState<MobileSettingsPage> {
  final _urlController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _status;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _readCurrentUrl();
  }

  Future<void> _readCurrentUrl() async {
    final url = await ref.read(githubDataServiceProvider).configuredUrl();
    if (!mounted) return;
    _urlController.text = url;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() {
        _status = 'Cole o link HTTPS do arquivo data/races.json.';
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _saving = true;
      _status = null;
    });

    try {
      final service = ref.read(githubDataServiceProvider);
      final snapshot = await service.testAndRead(url);
      await service.saveConfiguredUrl(url);
      ref.invalidate(appSnapshotProvider);
      if (!mounted) return;
      setState(() {
        _status = 'Conexão confirmada: ${snapshot.races.length} etapas, '
            '${snapshot.drivers.length} pilotos e ${snapshot.results.length} resultados.';
        _statusIsError = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fonte do GitHub conectada.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Não foi possível ler esse arquivo. Confira se o repositório '
            'é público, se o link termina em .json e se o arquivo foi enviado.\n$error';
        _statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _useDemoData() async {
    setState(() => _saving = true);
    await ref.read(githubDataServiceProvider).saveConfiguredUrl('');
    ref.invalidate(appSnapshotProvider);
    if (!mounted) return;
    _urlController.clear();
    setState(() {
      _saving = false;
      _status = 'Fonte removida. O aplicativo voltou aos dados de demonstração incluídos no APK.';
      _statusIsError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(
            eyebrow: '05 / Conexão de dados',
            title: 'GitHub',
            subtitle: 'Configure de onde o aplicativo deve carregar os resultados e as imagens do campeonato.',
          ),
          TdpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.cloud_download_rounded, color: TdpColors.accent),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ARQUIVO DE DADOS DO CAMPEONATO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Use o link público (Raw) do arquivo races.json. O APK consulta esse endereço sempre que você atualizar os dados.',
                  style: TextStyle(
                    color: TdpColors.muted,
                    fontSize: 12,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _urlController,
                  enabled: !_loading && !_saving,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    labelText: 'URL do arquivo races.json',
                    hintText: 'https://raw.githubusercontent.com/usuario/repositorio/main/data/races.json',
                    prefixIcon: Icon(Icons.link_rounded),
                    alignLabelWithHint: true,
                  ),
                  minLines: 2,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _loading || _saving ? null : _saveAndTest,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_sync_rounded),
                    label: Text(_saving ? 'Validando fonte...' : 'Testar e conectar'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : _useDemoData,
                    icon: const Icon(Icons.restore_rounded),
                    label: const Text('Usar dados de demonstração'),
                  ),
                ),
                if (_status != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (_statusIsError ? TdpColors.danger : TdpColors.lime)
                          .withValues(alpha: .09),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (_statusIsError ? TdpColors.danger : TdpColors.lime)
                            .withValues(alpha: .35),
                      ),
                    ),
                    child: Text(
                      _status!,
                      style: TextStyle(
                        color: _statusIsError ? TdpColors.danger : TdpColors.lime,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          TdpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'COMO PUBLICAR OS DADOS',
                  style: TextStyle(
                    color: TdpColors.accent,
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                _StepLine(number: '01', text: 'No aplicativo desktop, clique em “Gerar pacote GitHub” na barra superior ou em Mais ações → “Exportar dados + imagens para GitHub”.'),
                _StepLine(number: '02', text: 'Extraia o ZIP e envie as pastas data e images para a raiz de um repositório público.'),
                _StepLine(number: '03', text: 'Abra data/races.json no GitHub, toque em Raw e copie o endereço.'),
                _StepLine(number: '04', text: 'Cole o endereço acima e toque em “Testar e conectar”.'),
                const Divider(height: 24),
                const Text(
                  'O celular é somente para consulta. A importação de planilhas, edição dos pilotos e preparação dos resultados continuam no aplicativo desktop.',
                  style: TextStyle(
                    color: TdpColors.muted,
                    fontSize: 11,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => context.go('/dashboard'),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Voltar ao campeonato'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: TdpColors.accent.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: TdpColors.accent,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text,
              style: const TextStyle(
                color: TdpColors.muted,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
