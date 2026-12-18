import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PhotoStorageService {
  Future<String> saveDriverPhoto({
    required String pilotName,
    required String sourcePath,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists())
      throw const FileSystemException('Arquivo de foto não encontrado.');
    final length = await source.length();
    if (length > 12 * 1024 * 1024) {
      throw const FileSystemException('A foto ultrapassa o limite de 12 MB.');
    }
    final extension = p.extension(sourcePath).toLowerCase();
    const supported = <String>{'.png', '.jpg', '.jpeg', '.webp'};
    if (!supported.contains(extension)) {
      throw const FileSystemException('Use uma imagem PNG, JPG ou WEBP.');
    }
    final root = await getApplicationSupportDirectory();
    final directory = Directory(
      p.join(root.path, 'TDP Racing Next', 'driver_photos'),
    );
    await directory.create(recursive: true);
    final safeName = pilotName.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );
    final destination = File(
      p.join(
        directory.path,
        '${safeName}_${DateTime.now().microsecondsSinceEpoch}$extension',
      ),
    );
    await source.copy(destination.path);
    return destination.path;
  }

  Future<String> restorePhoto({
    required String pilotName,
    required List<int> bytes,
    required String extension,
  }) async {
    final root = await getApplicationSupportDirectory();
    final directory = Directory(
      p.join(root.path, 'TDP Racing Next', 'driver_photos'),
    );
    await directory.create(recursive: true);
    final safeName = pilotName.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );
    final normalizedExtension = extension.toLowerCase().replaceFirst(
      RegExp(r'^\.'),
      '',
    );
    const allowedExtensions = <String>{'png', 'jpg', 'jpeg', 'webp'};
    if (!allowedExtensions.contains(normalizedExtension)) {
      throw const FileSystemException('Extensão de foto inválida no backup.');
    }
    if (bytes.length > 12 * 1024 * 1024) {
      throw const FileSystemException(
        'A foto do backup ultrapassa o limite de 12 MB.',
      );
    }
    final destination = File(
      p.join(
        directory.path,
        '${safeName}_restore_${DateTime.now().microsecondsSinceEpoch}.$normalizedExtension',
      ),
    );
    await destination.writeAsBytes(bytes, flush: true);
    return destination.path;
  }
}
