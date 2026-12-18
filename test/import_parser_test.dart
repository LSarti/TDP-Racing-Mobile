import 'dart:convert';
import 'dart:typed_data';

import 'package:excel_plus/excel_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdp_racing_next/features/import/import_parser.dart';

void main() {
  test('lê CSV com cabeçalhos em português e campos com vírgulas', () {
    const csv =
        'CORREDOR;COLOCAÇÃO;PONTOS;MELHOR VOLTA\n'
        'PILOTO A;Primeiro;10;1:05.547\n'
        'PILOTO B;Segundo;7;1:06.010\n';
    final parsed = const ImportParser().parse(
      fileName: 'resultados.csv',
      bytes: Uint8List.fromList(utf8.encode(csv)),
    );
    expect(parsed.rows, hasLength(2));
    expect(parsed.rows.first.pilotName, 'PILOTO A');
    expect(parsed.rows.first.position, 1);
    expect(parsed.rows.first.points, 10);
    expect(parsed.rows.first.bestLapMs, 65547);
  });
  test('lê XLSX com texto, posição e melhor volta', () {
    final workbook = Excel.createExcel();
    final sheet = workbook['Sheet1'];
    sheet.updateCell(CellIndex.indexByString('A1'), TextCellValue('CORREDOR'));
    sheet.updateCell(CellIndex.indexByString('B1'), TextCellValue('COLOCAÇÃO'));
    sheet.updateCell(CellIndex.indexByString('C1'), TextCellValue('PONTOS'));
    sheet.updateCell(
      CellIndex.indexByString('D1'),
      TextCellValue('MELHOR VOLTA'),
    );
    sheet.updateCell(
      CellIndex.indexByString('A2'),
      TextCellValue('PILOTO XLSX'),
    );
    sheet.updateCell(CellIndex.indexByString('B2'), IntCellValue(1));
    sheet.updateCell(CellIndex.indexByString('C2'), IntCellValue(10));
    sheet.updateCell(CellIndex.indexByString('D2'), TextCellValue('1:04.321'));

    final bytes = workbook.save();
    expect(bytes, isNotNull);

    final parsed = const ImportParser().parse(
      fileName: 'resultado.xlsx',
      bytes: Uint8List.fromList(bytes!),
    );

    expect(parsed.rows, hasLength(1));
    expect(parsed.rows.single.pilotName, 'PILOTO XLSX');
    expect(parsed.rows.single.position, 1);
    expect(parsed.rows.single.bestLap, '1:04.321');
    expect(parsed.rows.single.bestLapMs, 64321);
  });
}
