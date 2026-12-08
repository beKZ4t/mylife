import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/data/database/app_database.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = newTestDb());
  tearDown(() => db.close());

  test('onCreate создаёт все таблицы и справочники, целостность в порядке', () async {
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
        .map((r) => r.read<String>('name'))
        .get();
    for (final t in db.tablesInInsertOrder) {
      expect(tables, contains(t.actualTableName));
    }
    expect(await db.select(db.categories).get(), isNotEmpty);
    expect(await db.select(db.exerciseLibrary).get(), hasLength(9));
    expect(await db.checkIntegrity(), isEmpty);
    expect(db.schemaVersion, AppDatabase.currentSchemaVersion);
  });

  test('индексы созданы', () async {
    final idx = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='index' AND name LIKE 'idx_%'")
        .get();
    expect(idx.length, greaterThanOrEqualTo(20));
  });

  test('внешние ключи включены: нельзя сослаться на несуществующий счёт', () async {
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.data.values.first, 1);
    final cat = (await db.select(db.categories).get()).first;
    expect(
      () => db.into(db.transactions).insert(TransactionsCompanion.insert(
          type: 'expense', amount: 100, categoryId: cat.id, accountId: 999,
          date: DateTime(2026), createdAt: DateTime(2026))),
      throwsA(isA<Exception>()),
    );
  });

  test('CHECK: сумма операции не может быть нулевой', () async {
    final acc = await db.into(db.accounts).insert(
        AccountsCompanion.insert(name: 'A', type: 'cash', createdAt: DateTime(2026)));
    final cat = (await db.select(db.categories).get()).first;
    expect(
      () => db.into(db.transactions).insert(TransactionsCompanion.insert(
          type: 'expense', amount: 0, categoryId: cat.id, accountId: acc,
          date: DateTime(2026), createdAt: DateTime(2026))),
      throwsA(isA<Exception>()),
    );
  });

  test('каскадное удаление: удаление счёта удаляет его операции', () async {
    final acc = await db.into(db.accounts).insert(
        AccountsCompanion.insert(name: 'A', type: 'cash', createdAt: DateTime(2026)));
    final cat = (await db.select(db.categories).get()).first;
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
        type: 'expense', amount: 500, categoryId: cat.id, accountId: acc,
        date: DateTime(2026), createdAt: DateTime(2026), comment: const Value('x')));
    await (db.delete(db.accounts)..where((t) => t.id.equals(acc))).go();
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.checkIntegrity(), isEmpty);
  });

  test('wipeAllData очищает данные и восстанавливает справочники', () async {
    await db.into(db.accounts).insert(
        AccountsCompanion.insert(name: 'A', type: 'cash', createdAt: DateTime(2026)));
    await db.wipeAllData();
    expect(await db.select(db.accounts).get(), isEmpty);
    expect(await db.select(db.categories).get(), isNotEmpty);
    expect(await db.checkIntegrity(), isEmpty);
  });

  test('миграция: повторное открытие существующей схемы не теряет данные', () async {
    // beforeOpen/onUpgrade идемпотентны (CREATE INDEX IF NOT EXISTS).
    await db.into(db.accounts).insert(
        AccountsCompanion.insert(name: 'A', type: 'cash', createdAt: DateTime(2026)));
    final m = db.createMigrator();
    await db.migration.onUpgrade(m, 1, AppDatabase.currentSchemaVersion);
    expect(await db.select(db.accounts).get(), hasLength(1));
  });
}
