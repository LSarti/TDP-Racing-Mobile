import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdp_racing_next/core/services/github_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GitHubDataService', () {
    test('parses published JSON and resolves relative image paths', () {
      final service = GitHubDataService();
      final source = jsonEncode({
        'schemaVersion': 1,
        'drivers': [
          {'id': 4, 'name': 'PILOTO A', 'photo': 'images/drivers/piloto-a.png'},
        ],
        'races': [
          {
            'id': 7,
            'name': 'KGV 08/26',
            'venue': 'KGV',
            'raceDate': '08/26',
            'trackCode': 'kgv_113',
            'trackLengthMeters': 865,
          },
        ],
        'results': [
          {
            'id': 12,
            'raceId': 7,
            'driverId': 4,
            'position': 1,
            'points': 10,
            'bestLap': '1:21.076',
            'bestLapMs': 81076,
          },
        ],
        'tracks': {'kgv_113': 'images/tracks/kgv_113.png'},
      });

      final snapshot = service.snapshotFromJson(
        source,
        sourceUrl:
            'https://raw.githubusercontent.com/example/tdp/main/data/races.json',
      );

      expect(snapshot.drivers.single.name, 'PILOTO A');
      expect(
        snapshot.drivers.single.photoUrl,
        'https://raw.githubusercontent.com/example/tdp/main/images/drivers/piloto-a.png',
      );
      expect(snapshot.races.single.trackLengthMeters, 865);
      expect(snapshot.results.single.bestLapMs, 81076);
      expect(
        snapshot.trackImages['kgv_113'],
        'https://raw.githubusercontent.com/example/tdp/main/images/tracks/kgv_113.png',
      );
      expect(snapshot.standings.single.points, 11);
    });


    test('uses the Kart repository photo when a published driver has no photo field', () {
      final service = GitHubDataService();
      final source = jsonEncode({
        'schemaVersion': 1,
        'drivers': [
          {'id': 1, 'name': 'BERTON'},
        ],
        'races': [
          {'id': 1, 'name': 'KGV 04/25', 'venue': 'KGV'},
        ],
        'results': [],
      });

      final snapshot = service.snapshotFromJson(source);
      expect(
        snapshot.drivers.single.photoUrl,
        'https://raw.githubusercontent.com/LSarti/Kart/main/Berton.png',
      );
    });

    test('reads the bundled legacy seed structure', () async {
      final service = GitHubDataService();
      final source = await rootBundle.loadString('assets/seed_data.json');
      final snapshot = service.snapshotFromJson(source);
      expect(snapshot.races, hasLength(3));
      expect(snapshot.drivers, isNotEmpty);
      expect(snapshot.results, hasLength(27));
    });
  });
}
