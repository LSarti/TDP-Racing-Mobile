import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:tdp_racing_next/core/services/photo_storage_service.dart';
import 'package:tdp_racing_next/data/repositories/race_repository.dart';

class BackupService {
  BackupService(this.repository, this.photoStorage);

  final RaceRepository repository;
  final PhotoStorageService photoStorage;

  Future<void> exportBackup() async {
    final payload = await repository.backupPayload();
    final drivers = (payload['drivers'] as List<dynamic>? ?? const <dynamic>[]);
    final exportedDrivers = <Map<String, dynamic>>[];
    for (final raw in drivers) {
      final driver = Map<String, dynamic>.from(raw as Map);
      final path = driver['photoPath'] as String?;
      if (path != null && path.isNotEmpty) {
        final file = File(path);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.length <= 12 * 1024 * 1024) {
            driver['photoBase64'] = base64Encode(bytes);
            driver['photoExtension'] = path.split('.').last.toLowerCase();
          }
        }
      }
      exportedDrivers.add(driver);
    }
    payload['drivers'] = exportedDrivers;
    final output = await FilePicker.saveFile(
      dialogTitle: 'Salvar backup do TDP Racing',
      fileName:
          'tdp-racing-backup-${DateTime.now().toIso8601String().substring(0, 10)}.json',
      bytes: Uint8List.fromList(
        utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
      ),
    );
    if (output == null) throw StateError('Backup cancelado.');
  }

  Future<void> restoreBackup() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return;
    final fileLength = file.lengthSync() ?? await file.length() ?? 0;
    if (fileLength > 160 * 1024 * 1024) {
      throw const FormatException('O backup ultrapassa o limite de 160 MB.');
    }
    final content = await file.readAsBytes();
    final payload = Map<String, dynamic>.from(
      jsonDecode(utf8.decode(content)) as Map,
    );
    final rawDrivers = (payload['drivers'] as List<dynamic>? ?? const [])
        .cast<dynamic>();
    final restoredDrivers = <Map<String, dynamic>>[];
    for (final raw in rawDrivers) {
      final driver = Map<String, dynamic>.from(raw as Map);
      final base64 = driver.remove('photoBase64') as String?;
      final extension = driver.remove('photoExtension') as String? ?? 'jpg';
      if (base64 != null && base64.isNotEmpty) {
        final saved = await photoStorage.restorePhoto(
          pilotName: driver['name'] as String,
          bytes: base64Decode(base64),
          extension: extension,
        );
        driver['photoPath'] = saved;
      }
      restoredDrivers.add(driver);
    }
    payload['drivers'] = restoredDrivers;
    await repository.restorePayload(payload);
  }
}
