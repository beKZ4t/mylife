import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/errors/domain_exception.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/backup/data/backup_service.dart';
import 'package:mylife/features/finance/data/finance_repository.dart';
import 'package:mylife/features/habits/data/habits_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late BackupService service;
  late Directory tmp;

  setUp(() async {
    db = newTestDb();
    tmp = await Directory.systemTemp.createTemp('mylife_backup_test');
    service = BackupService(db, documentsDir: () async => tmp);
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> seed(AppDatabase target) async {
    final fin = FinanceRepository(target);
    final a = await fin.addAccount(name: 'Kaspi', type: 'card', initialBalance: 100000);
    final cat = (await target.select(target.categories).get()).firstWhere((c) => c.type == 'expense');
    await fin.addTransaction(type: 'expense', amount: 2500, categoryId: cat.id, accountId: a, date: DateTime(2026, 2, 3), comment: 'Обед');
    final h = await HabitsRepository(target).addHabit(name: 'Вода');
    await HabitsRepository(target).toggle(h, DateTime(2026, 1, 1));
  }

  test('экспорт → импорт в чистую базу: данные совпадают', () async {
    await seed(db);
    final json = await service.exportJson();
    final info = service.validate(json);
    expect(info.schemaVersion, AppDatabase.currentSchemaVersion);
    expect(info.rowCounts['accounts'], 1);

    final other = newTestDb();
    final otherTmp = await Directory.systemTemp.createTemp('mylife_backup_other');
    final otherService = BackupService(other, documentsDir: () async => otherTmp);
    final safety = await otherService.restore(json);
    expect(safety.existsSync(), isTrue); // копия перед восстановлением
    final s = await FinanceRepository(other).loadSnapshot();
    expect(s.accounts.single.name, 'Kaspi');
    expect(s.transactions.single.comment, 'Обед');
    expect(s.transactions.single.date, DateTime(2026, 2, 3));
    expect(s.balances[s.accounts.single.id], 97500);
    expect(await other.select(other.habitCompletions).get(), hasLength(1));
    expect(await other.checkIntegrity(), isEmpty);
    // Повторный экспорт идентичен по данным.
    final again = jsonDecode(await otherService.exportJson()) as Map<String, dynamic>;
    final orig = jsonDecode(json) as Map<String, dynamic>;
    expect(again['tables'], orig['tables']);
    await other.close();
    await otherTmp.delete(recursive: true);
  });

  test('восстановление заменяет текущие данные; файл экспорта пишется на диск', () async {
    await seed(db);
    final file = await service.exportToFile();
    expect(file.existsSync(), isTrue);
    await FinanceRepository(db).addAccount(name: 'Лишний', type: 'cash');
    await service.restore(await file.readAsString());
    final s = await FinanceRepository(db).loadSnapshot();
    expect(s.accounts.map((a) => a.name), ['Kaspi']);
  });

  group('проверка формата и версии', () {
    test('не JSON', () => expect(() => service.validate('{oops'), throwsA(isA<DomainException>())));
    test('чужой файл', () => expect(() => service.validate('{"app":"Other"}'), throwsA(isA<DomainException>())));

    Map<String, dynamic> base() => {
          'app': BackupService.appId,
          'format': BackupService.formatId,
          'formatVersion': 1,
          'schemaVersion': 1,
          'tables': <String, dynamic>{},
        };

    test('более новая схема — отказ', () {
      final m = base()..['schemaVersion'] = 999;
      expect(() => service.validate(jsonEncode(m)), throwsA(isA<DomainException>()));
    });
    test('более новый формат — отказ', () {
      final m = base()..['formatVersion'] = 2;
      expect(() => service.validate(jsonEncode(m)), throwsA(isA<DomainException>()));
    });
    test('неизвестная таблица или поле — отказ', () {
      final m = base()..['tables'] = {'hacks': []};
      expect(() => service.validate(jsonEncode(m)), throwsA(isA<DomainException>()));
      final m2 = base()
        ..['tables'] = {
          'accounts': [
            {'id': 1, 'evil': 'x'}
          ]
        };
      expect(() => service.validate(jsonEncode(m2)), throwsA(isA<DomainException>()));
    });

    test('битые данные: восстановление откатывается, текущие данные целы', () async {
      await seed(db);
      final m = base()
        ..['tables'] = {
          'transactions': [
            // ссылка на несуществующий счёт
            {'id': 1, 'type': 'expense', 'amount': 10, 'category_id': 1, 'account_id': 777, 'date': 0, 'created_at': 0}
          ]
        };
      await expectLater(service.restore(jsonEncode(m)), throwsA(anything));
      final s = await FinanceRepository(db).loadSnapshot();
      expect(s.accounts.single.name, 'Kaspi');
      expect(s.transactions, hasLength(1));
    });
  });
}
