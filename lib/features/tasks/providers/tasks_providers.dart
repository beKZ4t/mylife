import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/db_provider.dart';
import '../data/tasks_repository.dart';

final tasksRepositoryProvider =
    Provider((ref) => TasksRepository(ref.watch(databaseProvider)));

final tasksProvider = StreamProvider<List<Task>>(
    (ref) => ref.watch(tasksRepositoryProvider).watchAll());
