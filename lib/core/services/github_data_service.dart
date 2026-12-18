import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/domain/race_calculations.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

/// Read-only data gateway used by the Android/iOS app.
/// The desktop remains the source of truth and publishes a JSON + images bundle.
class GitHubDataService {
  static const String _urlKey = 'tdp_github_data_url_v1';
  static const String _cacheKey = 'tdp_github_data_cache_v1';
  static const String _defaultUrl =
      'https://raw.githubusercontent.com/LSarti/Kart-Base/main/data/races.json';
  static const Duration _timeout = Duration(seconds: 18);

  Future<String> configuredUrl() async {
    final preferences = SharedPreferencesAsync();
    return await preferences.getString(_urlKey) ?? _defaultUrl;
  }

  Future<void> saveConfiguredUrl(String value) async {
    final preferences = SharedPreferencesAsync();
    final cleaned = value.trim();
    if (cleaned.isEmpty) {
      // Store an explicit empty value to opt into the bundled demo dataset.
      // A missing preference means the default Kart-Base repository.
      await preferences.setString(_urlKey, '');
      await preferences.remove(_cacheKey);
      return;
    }
    await preferences.setString(_urlKey, cleaned);
  }

  /// Fetches and validates a URL without making it the active source.
  /// The settings screen uses this before saving a new URL.
  Future<AppSnapshot> testAndRead(String value) async {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('Informe um link HTTPS válido para o JSON.');
    }

    final response = await http
        .get(
          uri,
          headers: const {
            'Accept': 'application/json',
            'Cache-Control': 'no-cache',
          },
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw StateError('O GitHub respondeu HTTP ${response.statusCode}.');
    }

    final decoded = utf8.decode(response.bodyBytes);
    final snapshot = snapshotFromJson(decoded, sourceUrl: uri.toString());
    final preferences = SharedPreferencesAsync();
    await preferences.setString(_cacheKey, decoded);
    return snapshot;
  }

  Future<AppSnapshot> loadSnapshot() async {
    final preferences = SharedPreferencesAsync();
    final configuredUrl = await preferences.getString(_urlKey);
    final url = configuredUrl ?? _defaultUrl;

    if (url.isNotEmpty) {
      try {
        return await testAndRead(url);
      } catch (_) {
        final cached = await preferences.getString(_cacheKey);
        if (cached != null && cached.isNotEmpty) {
          return snapshotFromJson(cached, sourceUrl: url);
        }
        if (configuredUrl == null) {
          // First launch without network: keep the app usable with bundled data.
          final bundled = await rootBundle.loadString('assets/seed_data.json');
          return snapshotFromJson(bundled);
        }
        rethrow;
      }
    }

    // A first launch without a configured repository still opens with the
    // bundled historic sample. Settings explains how to connect the live file.
    final bundled = await rootBundle.loadString('assets/seed_data.json');
    return snapshotFromJson(bundled);
  }

  /// Accepts the current TDP JSON export and the legacy seed/backup structure.
  AppSnapshot snapshotFromJson(String source, {String? sourceUrl}) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('O arquivo precisa conter um objeto JSON.');
    }

    if (decoded['drivers'] is List &&
        decoded['races'] is List &&
        decoded['results'] is List) {
      return _parsePublishedPayload(decoded, sourceUrl: sourceUrl);
    }
    if (decoded['data'] is List && decoded['raceOrder'] is List) {
      return _parseLegacyPayload(decoded);
    }

    throw const FormatException(
      'JSON não reconhecido. Use o pacote de dados exportado pelo TDP Racing.',
    );
  }

  AppSnapshot _parsePublishedPayload(
    Map<String, dynamic> payload, {
    String? sourceUrl,
  }) {
    final assetBase = _assetBase(payload, sourceUrl);
    const driverPhotoBase = 'https://raw.githubusercontent.com/LSarti/Kart/main/';
    const driverPhotoFiles = <String, String>{
      'BERTON': 'Berton.png', 'GUIMA': 'Guima.png', 'REX': 'Rex.png',
      'ROBINHO': 'Robinho.png', 'HENRIQUE': 'Henrique.png', 'ROSE': 'Rose.png',
      'NICOLAS': 'Nicolas.png', 'LUCAS': 'Lucas.png', 'GUILHERME': 'Guilherme.png',
      'HIRO': 'Hiro.png', 'RIAN': 'Rian.png', 'CAUA': 'Caua.png',
    };

    String? resolveImage(dynamic value) {
      if (value == null) return null;
      final raw = value.toString().trim();
      if (raw.isEmpty) return null;
      final uri = Uri.tryParse(raw);
      if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
        return raw;
      }
      if (raw.startsWith('data:image/')) return raw;
      if (assetBase == null) return null;
      return assetBase.resolve(raw).toString();
    }

    final driverRows = (payload['drivers'] as List<dynamic>)
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    final raceRows = (payload['races'] as List<dynamic>)
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    final resultRows = (payload['results'] as List<dynamic>)
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();

    final drivers = <Driver>[];
    for (var index = 0; index < driverRows.length; index++) {
      final row = driverRows[index];
      final name = (row['name'] ?? '').toString().trim();
      if (name.isEmpty) continue;
      drivers.add(
        Driver(
          id: _intValue(row['id'], index + 1),
          name: name,
          photoPath: null,
          photoUrl: resolveImage(row['photo'] ?? row['photoUrl']) ??
              (driverPhotoFiles[name.toUpperCase()] == null
                  ? null
                  : '$driverPhotoBase${driverPhotoFiles[name.toUpperCase()]}'),
          isActive: row['isActive'] != false,
          createdAt: _dateValue(row['createdAt']),
        ),
      );
    }

    final races = <Race>[];
    for (var index = 0; index < raceRows.length; index++) {
      final row = raceRows[index];
      final name = (row['name'] ?? '').toString().trim();
      if (name.isEmpty) continue;
      races.add(
        Race(
          id: _intValue(row['id'], index + 1),
          name: name,
          venue: (row['venue'] ?? 'KGV').toString(),
          raceDate: row['raceDate']?.toString(),
          trackCode: (row['trackCode'] ?? 'kgv_113').toString(),
          trackLengthMeters: _nullableInt(row['trackLengthMeters']),
          configurationNote: row['configurationNote']?.toString(),
          createdAt: _dateValue(row['createdAt']),
        ),
      );
    }

    final results = <RaceResult>[];
    for (var index = 0; index < resultRows.length; index++) {
      final row = resultRows[index];
      final raceId = _nullableInt(row['raceId']);
      final driverId = _nullableInt(row['driverId']);
      if (raceId == null || driverId == null) continue;
      final bestLap = row['bestLap']?.toString();
      results.add(
        RaceResult(
          id: _intValue(row['id'], index + 1),
          raceId: raceId,
          driverId: driverId,
          position: _intValue(row['position'], 99),
          points: _doubleValue(row['points']),
          bestLap: bestLap,
          bestLapMs: _nullableInt(row['bestLapMs']) ?? parseLapTimeMs(bestLap),
          sourceFile: null,
          importBatchId: null,
        ),
      );
    }

    final trackImages = <String, String>{};
    final rawTracks = payload['tracks'];
    if (rawTracks is Map) {
      for (final entry in rawTracks.entries) {
        final resolved = resolveImage(entry.value);
        if (resolved != null) trackImages[entry.key.toString()] = resolved;
      }
    }

    return AppSnapshot(
      drivers: drivers,
      races: races,
      results: results,
      trackImages: trackImages,
    );
  }

  AppSnapshot _parseLegacyPayload(Map<String, dynamic> payload) {
    final rows = (payload['data'] as List<dynamic>)
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    final raceNames = (payload['raceOrder'] as List<dynamic>)
        .map((item) => item.toString())
        .toList();
    final photoMap = payload['photos'] is Map
        ? Map<String, dynamic>.from(payload['photos'] as Map)
        : <String, dynamic>{};

    final names = rows
        .map((row) => (row['piloto'] ?? '').toString().trim().toUpperCase())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final driverIds = <String, int>{};
    final drivers = <Driver>[];
    for (var index = 0; index < names.length; index++) {
      final name = names[index];
      final id = index + 1;
      driverIds[name] = id;
      drivers.add(
        Driver(
          id: id,
          name: name,
          photoPath: null,
          photoUrl: photoMap[name]?.toString(),
          isActive: true,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
    }

    final raceIds = <String, int>{};
    final races = <Race>[];
    for (var index = 0; index < raceNames.length; index++) {
      final name = raceNames[index];
      final dream = name.toUpperCase().contains('DREAM');
      raceIds[name] = index + 1;
      races.add(
        Race(
          id: index + 1,
          name: name,
          venue: dream ? 'DREAM CAR' : 'KGV',
          raceDate: name.split(' ').last,
          trackCode: dream ? 'dreamcar' : 'kgv_113',
          trackLengthMeters: null,
          configurationNote: null,
          createdAt: DateTime.utc(2026, 1, index + 1),
        ),
      );
    }

    final results = <RaceResult>[];
    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final raceName = (row['raceKey'] ?? '').toString();
      final pilotName = (row['piloto'] ?? '').toString().trim().toUpperCase();
      final raceId = raceIds[raceName];
      final driverId = driverIds[pilotName];
      if (raceId == null || driverId == null) continue;
      final lap = row['volta']?.toString();
      results.add(
        RaceResult(
          id: index + 1,
          raceId: raceId,
          driverId: driverId,
          position: positionFromText(row['posicao']?.toString()),
          points: _doubleValue(row['pontos']),
          bestLap: lap,
          bestLapMs: parseLapTimeMs(lap),
          sourceFile: null,
          importBatchId: null,
        ),
      );
    }

    return AppSnapshot(
      drivers: drivers,
      races: races,
      results: results,
    );
  }

  Uri? _assetBase(Map<String, dynamic> payload, String? sourceUrl) {
    final explicit = payload['assetsBaseUrl']?.toString();
    if (explicit != null && explicit.trim().isNotEmpty) {
      return Uri.tryParse(explicit.trim());
    }
    if (sourceUrl == null) return null;
    final uri = Uri.tryParse(sourceUrl);
    if (uri == null) return null;
    // The published bundle places races.json in /data and image files in /images.
    return uri.resolve('../');
  }

  static int _intValue(dynamic value, int fallback) =>
      _nullableInt(value) ?? fallback;

  static int? _nullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString());
  }

  static double _doubleValue(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  static DateTime _dateValue(dynamic value) {
    if (value == null) return DateTime.utc(2026, 1, 1);
    return DateTime.tryParse(value.toString()) ?? DateTime.utc(2026, 1, 1);
  }
}
