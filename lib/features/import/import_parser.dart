import 'dart:convert';
import 'dart:typed_data';

import 'package:excel_plus/excel_plus.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class ParsedImport {
  const ParsedImport({
    required this.rows,
    required this.warnings,
    required this.sheetName,
  });

  final List<ImportDraftRow> rows;
  final List<String> warnings;
  final String sheetName;
}

/// Parses the spreadsheet into a preview model. It does not write to SQLite.
/// The actual import is committed only after the user reviews and confirms it.
class ImportParser {
  const ImportParser();

  ParsedImport parse({required String fileName, required Uint8List bytes}) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.csv')) {
      return _parseMatrix(
        _parseCsv(utf8.decode(bytes, allowMalformed: true)),
        sheetName: 'CSV',
      );
    }
    if (lower.endsWith('.xlsx') || lower.endsWith('.xls')) {
      final workbook = Excel.decodeBytes(bytes);
      return _parseWorkbook(workbook);
    }
    throw const FormatException(
      'Formato não suportado. Use .xlsx, .xls ou .csv.',
    );
  }

  /// Decodes Excel in a background isolate to avoid freezing the desktop UI.
  Future<ParsedImport> parseAsync({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.csv')) {
      return parse(fileName: fileName, bytes: bytes);
    }
    if (lower.endsWith('.xlsx') || lower.endsWith('.xls')) {
      final workbook = await Excel.decodeBytesAsync(bytes);
      return _parseWorkbook(workbook);
    }
    throw const FormatException(
      'Formato não suportado. Use .xlsx, .xls ou .csv.',
    );
  }

  ParsedImport _parseWorkbook(Excel workbook) {
    if (workbook.tables.isEmpty) {
      throw const FormatException('A planilha não contém abas legíveis.');
    }
    final sheetName = workbook.tables.keys.first;
    final sheet = workbook[sheetName];
    final matrix = sheet.rows
        .map((row) => row.map(_cellText).toList(growable: false))
        .toList(growable: false);
    return _parseMatrix(matrix, sheetName: sheetName);
  }

  ParsedImport _parseMatrix(
    List<List<String>> matrix, {
    required String sheetName,
  }) {
    if (matrix.length < 2) {
      throw const FormatException(
        'A planilha precisa ter cabeçalho e pelo menos uma linha.',
      );
    }

    final headers = matrix.first.map(normalizeHeader).toList(growable: false);
    final pilotCol = _findColumn(headers, const [
      'corredor',
      'piloto',
      'driver',
      'nome',
      'competidor',
    ]);
    final positionCol = _findColumn(headers, const [
      'colocacao',
      'posicao',
      'position',
      'lugar',
      'rank',
    ]);
    final pointsCol = _findColumn(headers, const [
      'pontos',
      'points',
      'pontuacao',
      'score',
    ]);
    final lapCol = _findColumn(headers, const [
      'melhorvolta',
      'bestlap',
      'volta',
      'tempovolta',
      'lap',
    ]);

    if (pilotCol < 0) {
      throw const FormatException('Não encontrei a coluna de piloto/corredor.');
    }

    final warnings = <String>[];
    if (positionCol < 0) {
      warnings.add(
        'Coluna de posição ausente: a ordem original das linhas será usada.',
      );
    }
    if (pointsCol < 0) {
      warnings.add(
        'Coluna de pontos ausente: a pontuação será calculada pelas posições.',
      );
    }

    final result = <ImportDraftRow>[];
    final seenPilots = <String>{};
    for (var index = 1; index < matrix.length; index++) {
      final row = matrix[index];
      final pilot = _valueAt(row, pilotCol).trim();
      if (pilot.isEmpty) continue;

      final pilotName = pilot.toUpperCase();
      final positionText = positionCol >= 0 ? _valueAt(row, positionCol) : '';
      final position = positionText.isEmpty
          ? result.length + 1
          : positionFromText(positionText);
      final rawPoints = pointsCol >= 0 ? _valueAt(row, pointsCol) : '';
      final parsedPoints = _parseNumber(rawPoints);
      final points = parsedPoints ?? pointsForPosition(position).toDouble();
      final lap = lapCol >= 0 ? _valueAt(row, lapCol).trim() : '';

      if (!seenPilots.add(pilotName)) {
        warnings.add(
          'O piloto $pilotName aparece mais de uma vez. Revise as linhas antes de confirmar.',
        );
      }

      result.add(
        ImportDraftRow(
          pilotName: pilotName,
          position: position,
          points: points,
          bestLap: lap.isEmpty ? null : lap,
          bestLapMs: parseLapTimeMs(lap),
        ),
      );
    }

    if (result.isEmpty) {
      throw const FormatException(
        'Não encontrei resultados com nomes de pilotos.',
      );
    }
    return ParsedImport(rows: result, warnings: warnings, sheetName: sheetName);
  }

  int _findColumn(List<String> headers, List<String> aliases) {
    for (var i = 0; i < headers.length; i++) {
      if (aliases.contains(headers[i])) return i;
    }
    return -1;
  }

  String _valueAt(List<String> row, int index) =>
      index >= 0 && index < row.length ? row[index] : '';

  double? _parseNumber(String raw) {
    final value = raw.trim().replaceAll(' ', '').replaceAll(',', '.');
    return value.isEmpty ? null : double.tryParse(value);
  }

  String _cellText(dynamic cell) {
    final value = cell?.value;
    if (value == null) return '';
    return switch (value) {
      TextCellValue(:final value) => value.text ?? '',
      IntCellValue(:final value) => value.toString(),
      DoubleCellValue(:final value) => value.toString(),
      BoolCellValue(:final value) => value.toString(),
      DateCellValue() => value.asDateTimeLocal().toIso8601String(),
      DateTimeCellValue() => value.asDateTimeLocal().toIso8601String(),
      TimeCellValue(
        :final hour,
        :final minute,
        :final second,
        :final millisecond,
        :final microsecond,
      ) =>
        _formatExcelTime(
          Duration(
            hours: hour,
            minutes: minute,
            seconds: second,
            milliseconds: millisecond,
            microseconds: microsecond,
          ),
        ),
      // Formula metadata can be absent in workbooks that store only a cached value.
      FormulaCellValue(:final formula) => formula,
      _ => value.toString(),
    };
  }

  String _formatExcelTime(Duration value) {
    final totalMinutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60);
    final milliseconds = value.inMilliseconds.remainder(1000);
    return '$totalMinutes:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(3, '0')}';
  }

  List<List<String>> _parseCsv(String source) {
    final text = source.replaceFirst('\uFEFF', '');
    final lines = text.split(RegExp(r'\r?\n'));
    final firstLine = lines.isEmpty ? '' : lines.first;
    final semicolons = ';'.allMatches(firstLine).length;
    final commas = ','.allMatches(firstLine).length;
    final delimiter = semicolons > commas ? ';' : ',';
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;

    for (var index = 0; index < text.length; index++) {
      final char = text[index];
      if (char == '"') {
        if (quoted && index + 1 < text.length && text[index + 1] == '"') {
          cell.write('"');
          index++;
        } else {
          quoted = !quoted;
        }
      } else if (char == delimiter && !quoted) {
        row.add(cell.toString());
        cell.clear();
      } else if ((char == '\n' || char == '\r') && !quoted) {
        if (char == '\r' &&
            index + 1 < text.length &&
            text[index + 1] == '\n') {
          index++;
        }
        row.add(cell.toString());
        cell.clear();
        if (row.any((item) => item.trim().isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        cell.write(char);
      }
    }

    row.add(cell.toString());
    if (row.any((item) => item.trim().isNotEmpty)) rows.add(row);
    if (quoted) {
      throw const FormatException('O CSV contém aspas sem fechamento.');
    }
    return rows;
  }
}
