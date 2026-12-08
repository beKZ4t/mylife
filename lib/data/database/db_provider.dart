import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Единственный экземпляр базы на всё приложение.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Реактивная загрузка: выполняет [load] сразу и повторно при любом
/// изменении указанных таблиц. Используется для «снимков» модулей,
/// где расчёт опирается на несколько таблиц сразу.
Stream<T> watchTables<T>(
  AppDatabase db,
  Iterable<TableInfo<Table, dynamic>> tables,
  Future<T> Function() load,
) async* {
  yield await load();
  await for (final _ in db.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
    yield await load();
  }
}
