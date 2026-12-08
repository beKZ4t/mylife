import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/db_provider.dart';
import '../data/goals_repository.dart';

final goalsRepositoryProvider =
    Provider((ref) => GoalsRepository(ref.watch(databaseProvider)));

final goalsProvider = StreamProvider<List<GoalView>>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  return watchTables(repo.db, repo.watchedTables, repo.loadAll);
});
