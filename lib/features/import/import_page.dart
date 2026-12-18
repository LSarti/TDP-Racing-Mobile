import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/features/import/import_parser.dart';
import 'package:tdp_racing_next/core/services/photo_storage_service.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});
  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  final _raceNameController = TextEditingController();
  final _raceDateController = TextEditingController();
  final _parser = const ImportParser();
  final _photoStorage = PhotoStorageService();
  List<ImportDraftRow> _rows = [];
  List<String> _warnings = [];
  Map<String, String?> _pilotLinks = {};
  Map<String, String> _photoPaths = {};
  String? _sourceFile;
  String _venue = 'KGV';
  String _trackCode = 'kgv_113';
  String _sheetName = '';
  bool _loading = false;
  bool _saving = false;
  String? _lastMessage;

  @override
  void dispose() {
    _raceNameController.dispose();
    _raceDateController.dispose();
    super.dispose();
  }

  Future<void> _pickWorkbook() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'xls', 'csv'],
    );
    if (!mounted || files.isEmpty) return;
    final file = files.first;
    setState(() => _loading = true);
    try {
      final bytes = await file.readAsBytes();
      final parsed = await _parser.parseAsync(
        fileName: file.name,
        bytes: bytes,
      );
      if (!mounted) return;
      final existing = await ref.read(appSnapshotProvider.future);
      if (!mounted) return;
      final pilots = parsed.rows.map((row) => row.pilotName).toSet();
      final links = <String, String?>{};
      for (final pilot in pilots) {
        final matches = existing.drivers
            .where((driver) => driver.name.toUpperCase() == pilot)
            .toList();
        links[pilot] = matches.isEmpty ? '__NEW__' : matches.first.name;
      }
      final inferredVenue = file.name.toUpperCase().contains('DREAM')
          ? 'DREAM CAR'
          : 'KGV';
      setState(() {
        _rows = parsed.rows;
        _warnings = parsed.warnings;
        _pilotLinks = links;
        _photoPaths = {};
        _sourceFile = file.name;
        _sheetName = parsed.sheetName;
        _venue = inferredVenue;
        _trackCode = inferredVenue == 'DREAM CAR' ? 'dreamcar' : 'kgv_113';
        _raceNameController.text =
            '${inferredVenue} ${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year.toString().substring(2)}';
        _lastMessage = null;
      });
    } catch (error) {
      _showMessage('Não foi possível ler a planilha: $error', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickPilotPhoto(String pilot) async {
    final selected = await FilePicker.pickFile(
      type: FileType.image,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
    );
    if (selected == null || selected.path == null) return;
    try {
      final path = await _photoStorage.saveDriverPhoto(
        pilotName: pilot,
        sourcePath: selected.path!,
      );
      if (mounted) setState(() => _photoPaths[pilot] = path);
    } catch (error) {
      _showMessage(
        'Não foi possível salvar a foto de $pilot: $error',
        error: true,
      );
    }
  }

  Future<void> _commitImport() async {
    final name = _raceNameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Informe o nome da etapa.', error: true);
      return;
    }
    if (_rows.where((row) => row.include).isEmpty) {
      _showMessage('Selecione ao menos um resultado.', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final summary = await ref
          .read(raceRepositoryProvider)
          .commitImport(
            raceName: name.toUpperCase(),
            venue: _venue,
            raceDate: _raceDateController.text.trim(),
            trackCode: _trackCode,
            sourceFile: _sourceFile ?? 'importação manual',
            rows: _rows,
            driverLinks: _pilotLinks,
            photoPaths: _photoPaths,
          );
      ref.invalidate(appSnapshotProvider);
      if (mounted) {
        setState(() {
          _lastMessage =
              'Importação confirmada: ${summary.insertedRows} resultados, ${summary.createdDrivers} pilotos novos e ${summary.skippedDuplicates} duplicados ignorados.';
          _rows = [];
          _warnings = [];
          _pilotLinks = {};
          _photoPaths = {};
          _sourceFile = null;
          _sheetName = '';
        });
        _raceNameController.clear();
        _raceDateController.clear();
      }
    } catch (error) {
      _showMessage('A importação não foi concluída: $error', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? TdpColors.danger : TdpColors.accentDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(appSnapshotProvider);
    return snapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Erro ao carregar pilotos: $error')),
      data: (data) {
        final pilots = _rows.map((row) => row.pilotName).toSet().toList()
          ..sort();
        final selectedCount = _rows.where((row) => row.include).length;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                eyebrow: '06 / Data intake',
                title: 'Importar resultados',
                subtitle: 'Leia a planilha, associe pilotos e escolha exatamente quais resultados entram no campeonato.',
                trailing: OutlinedButton.icon(
                  onPressed: _loading ? null : _pickWorkbook,
                  icon: const Icon(Icons.folder_open_rounded),
                  label: const Text('Selecionar Excel / CSV'),
                ),
              ),
              if (_lastMessage != null) ...[
                TdpCard(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: TdpColors.lime,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _lastMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (_rows.isEmpty)
                TdpCard(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: TdpColors.accent.withValues(alpha: .1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.table_view_rounded,
                            color: TdpColors.accent,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Importe a planilha da próxima corrida',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Aceita Excel (.xlsx / .xls) e CSV. Nada é salvo até você revisar e confirmar.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: TdpColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _loading ? null : _pickWorkbook,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(
                            _loading
                                ? 'Lendo arquivo...'
                                : 'Selecionar arquivo',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 950;
                    final settings = TdpCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'IDENTIFICAÇÃO DA ETAPA',
                            style: TextStyle(
                              color: TdpColors.accent,
                              fontSize: 10,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _raceNameController,
                            decoration: const InputDecoration(
                              labelText: 'Nome da corrida',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _raceDateController,
                            decoration: const InputDecoration(
                              labelText: 'Data (opcional)',
                              hintText: 'DD/MM/AAAA',
                            ),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            value: _venue,
                            decoration: const InputDecoration(
                              labelText: 'Kartódromo',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'KGV',
                                child: Text('Granja Viana / KGV'),
                              ),
                              DropdownMenuItem(
                                value: 'DREAM CAR',
                                child: Text('Dream Car'),
                              ),
                            ],
                            onChanged: (value) => setState(() {
                              _venue = value ?? 'KGV';
                              _trackCode = _venue == 'DREAM CAR'
                                  ? 'dreamcar'
                                  : 'kgv_113';
                            }),
                          ),
                          if (_venue == 'KGV') ...[
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              initialValue: _trackCode,
                              decoration: const InputDecoration(
                                labelText: 'Traçado do KGV',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'kgv_111',
                                  child: Text('KGV 111'),
                                ),
                                DropdownMenuItem(
                                  value: 'kgv_113',
                                  child: Text('KGV 113'),
                                ),
                                DropdownMenuItem(
                                  value: 'kgv_115',
                                  child: Text('KGV 115'),
                                ),
                                DropdownMenuItem(
                                  value: 'kgv_145',
                                  child: Text('KGV 145'),
                                ),
                              ],
                              onChanged: (value) => setState(
                                () => _trackCode = value ?? 'kgv_113',
                              ),
                            ),
                          ],
                          const SizedBox(height: 11),
                          Text(
                            'Aba lida: $_sheetName',
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            'Arquivo: $_sourceFile',
                            style: const TextStyle(
                              color: TdpColors.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    );
                    final review = TdpCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'RESULTADOS DETECTADOS',
                                  style: TextStyle(
                                    color: TdpColors.accent,
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              Text(
                                '$selectedCount/${_rows.length} selecionados',
                                style: const TextStyle(
                                  color: TdpColors.lime,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (_warnings.isNotEmpty)
                            ..._warnings.map(
                              (warning) => Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.info_outline_rounded,
                                      color: TdpColors.amber,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        warning,
                                        style: const TextStyle(
                                          color: TdpColors.amber,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ..._rows.asMap().entries.map((entry) {
                            final row = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 7),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: row.include
                                    ? TdpColors.background
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: TdpColors.border),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: row.include,
                                    onChanged: (value) => setState(
                                      () => row.include = value ?? false,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  SizedBox(
                                    width: 26,
                                    child: Text(
                                      '${row.position}º',
                                      style: const TextStyle(
                                        color: TdpColors.accent,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      row.pilotName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${row.points.toStringAsFixed(0)} pts',
                                    style: const TextStyle(
                                      color: TdpColors.lime,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    row.bestLap ?? '—',
                                    style: const TextStyle(
                                      color: TdpColors.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                    return stacked
                        ? Column(
                            children: [
                              settings,
                              const SizedBox(height: 12),
                              review,
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 300, child: settings),
                              const SizedBox(width: 14),
                              Expanded(child: review),
                            ],
                          );
                  },
                ),
                const SizedBox(height: 14),
                TdpCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ASSOCIAR PILOTOS E FOTOS',
                        style: TextStyle(
                          color: TdpColors.accent,
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Para cada nome da planilha, escolha um cadastro existente ou crie um novo piloto. A foto fica salva localmente no perfil.',
                        style: TextStyle(color: TdpColors.muted, fontSize: 11),
                      ),
                      const SizedBox(height: 14),
                      ...pilots.map((pilot) {
                        final match = _pilotLinks[pilot] ?? '__NEW__';
                        final photo = _photoPaths[pilot];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 11),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: TdpColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: TdpColors.border),
                            ),
                            child: Row(
                              children: [
                                if (photo != null && File(photo).existsSync())
                                  ClipOval(
                                    child: Image.file(
                                      File(photo),
                                      width: 38,
                                      height: 38,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: TdpColors.surfaceRaised,
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    child: Center(
                                      child: Text(
                                        pilot.substring(0, 1),
                                        style: const TextStyle(
                                          color: TdpColors.accent,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 120,
                                  child: Text(
                                    pilot,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: DropdownButton<String>(
                                    isExpanded: true,
                                    value: match,
                                    underline: const SizedBox.shrink(),
                                    items: [
                                      DropdownMenuItem(
                                        value: '__NEW__',
                                        child: Text(
                                          'Cadastrar novo: $pilot',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ),
                                      ...data.drivers.map(
                                        (driver) => DropdownMenuItem(
                                          value: driver.name,
                                          child: Text(
                                            'Usar cadastro: ${driver.name}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (value) => setState(
                                      () => _pilotLinks[pilot] =
                                          value ?? '__NEW__',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton.icon(
                                  onPressed: () => _pickPilotPhoto(pilot),
                                  icon: const Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 15,
                                  ),
                                  label: Text(
                                    photo == null ? 'Foto' : 'Trocar foto',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: _pickWorkbook,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Trocar arquivo'),
                          ),
                          const Spacer(),
                          FilledButton.icon(
                            onPressed: _saving ? null : _commitImport,
                            icon: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: TdpColors.background,
                                    ),
                                  )
                                : const Icon(Icons.check_rounded),
                            label: Text(
                              _saving
                                  ? 'Importando...'
                                  : 'Confirmar importação',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
