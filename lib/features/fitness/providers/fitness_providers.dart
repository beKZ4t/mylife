import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/db_provider.dart';
import '../data/fitness_repository.dart';

final fitnessRepositoryProvider =
    Provider((ref) => FitnessRepository(ref.watch(databaseProvider)));

final fitnessSnapshotProvider = StreamProvider<FitnessSnapshot>((ref) {
  final repo = ref.watch(fitnessRepositoryProvider);
  return watchTables(repo.db, repo.watchedTables, repo.loadSnapshot);
});

/// Детали конкретной тренировки (живое обновление во время тренировки).
final workoutDetailProvider =
    StreamProvider.family<WorkoutDetail?, int>((ref, sessionId) {
  final repo = ref.watch(fitnessRepositoryProvider);
  return watchTables(
      repo.db, repo.workoutTables, () => repo.loadWorkout(sessionId));
});
