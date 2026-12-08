import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/db_provider.dart';
import '../data/habits_repository.dart';

final habitsRepositoryProvider =
    Provider((ref) => HabitsRepository(ref.watch(databaseProvider)));

final habitsSnapshotProvider = StreamProvider<HabitsSnapshot>((ref) {
  final repo = ref.watch(habitsRepositoryProvider);
  return watchTables(repo.db, repo.watchedTables, () => repo.loadSnapshot());
});
