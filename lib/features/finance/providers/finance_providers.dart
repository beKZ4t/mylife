import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/db_provider.dart';
import '../data/finance_repository.dart';

final financeRepositoryProvider =
    Provider((ref) => FinanceRepository(ref.watch(databaseProvider)));

/// Реактивный финансовый срез: пересчитывается при изменении любой
/// финансовой таблицы. Заодно обновляет снимок капитала текущего месяца.
final financeSnapshotProvider = StreamProvider<FinanceSnapshot>((ref) {
  final repo = ref.watch(financeRepositoryProvider);
  return watchTables(repo.db, repo.watchedTables, () async {
    final s = await repo.loadSnapshot();
    if (!s.isEmpty) await repo.saveNetWorthSnapshot(s.netWorth);
    return s;
  });
});

final netWorthHistoryProvider = StreamProvider<List<NetWorthSnapshot>>(
    (ref) => ref.watch(financeRepositoryProvider).watchNetWorthHistory());
