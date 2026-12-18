import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdp_racing_next/core/services/github_data_service.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';
import 'package:tdp_racing_next/data/repositories/race_repository.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

/// Android/iOS use a read-only view backed by a public GitHub JSON file.
/// Windows/Linux/macOS keep using the local SQLite database and import tools.
bool get isMobileReadOnly => !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
     defaultTargetPlatform == TargetPlatform.iOS);

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final raceRepositoryProvider = Provider<RaceRepository>((ref) {
  return RaceRepository(ref.watch(databaseProvider));
});

final githubDataServiceProvider = Provider<GitHubDataService>((ref) {
  return GitHubDataService();
});

final initializeDatabaseProvider = FutureProvider<void>((ref) async {
  await ref.watch(raceRepositoryProvider).seedIfEmpty();
});

final appSnapshotProvider = FutureProvider<AppSnapshot>((ref) async {
  if (isMobileReadOnly) {
    return ref.watch(githubDataServiceProvider).loadSnapshot();
  }
  await ref.watch(initializeDatabaseProvider.future);
  return ref.watch(raceRepositoryProvider).snapshot();
});

final appStartupProvider = FutureProvider<void>((ref) async {
  if (isMobileReadOnly) {
    // Validate and cache the public GitHub snapshot before rendering the shell.
    await ref.watch(githubDataServiceProvider).loadSnapshot();
    return;
  }
  await ref.watch(initializeDatabaseProvider.future);
});
