import 'package:flutter_test/flutter_test.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';

void main() {
  group('Pontuação do campeonato', () {
    test('aplica a tabela oficial de pontos', () {
      expect(pointsForPosition(1), 10);
      expect(pointsForPosition(2), 7);
      expect(pointsForPosition(3), 5);
      expect(pointsForPosition(4), 3);
      expect(pointsForPosition(5), 2);
      expect(pointsForPosition(6), 1);
      expect(pointsForPosition(7), 0);
    });
  });

  group('Conversão de volta', () {
    test('lê minutos, segundos e milissegundos', () {
      expect(parseLapTimeMs('1:05.547'), 65547);
      expect(parseLapTimeMs('1:02.699'), 62699);
      expect(parseLapTimeMs('00:37.30'), 37300);
      expect(parseLapTimeMs('00:00:39.07'), 39070);
      expect(parseLapTimeMs('1:02:699'), 62699);
      expect(parseLapTimeMs('37,300'), 37300);
    });

    test('retorna null para valores inválidos', () {
      expect(parseLapTimeMs('tempo indisponível'), isNull);
      expect(parseLapTimeMs(null), isNull);
    });
  });

  test('normaliza cabeçalhos em português', () {
    expect(normalizeHeader('MELHOR VOLTA'), 'melhorvolta');
    expect(normalizeHeader('COLOCAÇÃO'), 'colocacao');
  });
}
