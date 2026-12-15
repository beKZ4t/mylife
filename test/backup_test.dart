import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:cross_file/cross_file.dart';
import 'package:mylife/core/errors/domain_exception.dart';
import 'package:mylife/core/storage/local_store.dart';
import 'package:mylife/features/fitness/data/fitness_repository.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/backup/data/backup_service.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late BackupService service;
  late Directory tmp;

  setUp(() async {
    db = newTestDb();
    tmp = await Directory.systemTemp.createTemp('mylife_backup_test');
    service = BackupService(db, store: FileBackupStore(() async => tmp));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<int> addAccount(AppDatabase target, String name) => target
      .into(target.accounts)
      .insert(AccountsCompanion.insert(name: name, type: 'cash', createdAt: DateTime(2026)));

  Future<List<String>> accounts(AppDatabase target) async =>
      (await target.select(target.accounts).get()).map((a) => a.name).toList();

  /// Финансы и привычки из приложения убраны, но их таблицы остались:
  /// старые данные и копии с ними должны переноситься без потерь.
  Future<void> seed(AppDatabase target) async {
    final a = await addAccount(target, 'Kaspi');
    final cat = (await target.select(target.categories).get()).firstWhere((c) => c.type == 'expense');
    await target.into(target.transactions).insert(TransactionsCompanion.insert(
        type: 'expense', amount: 2500, categoryId: cat.id, accountId: a,
        date: DateTime(2026, 2, 3), comment: const Value('Обед'), createdAt: DateTime(2026)));
    final h = await target.into(target.habits).insert(HabitsCompanion.insert(name: 'Вода', createdAt: DateTime(2026)));
    await target.into(target.habitCompletions).insert(HabitCompletionsCompanion.insert(
        habitId: h, dayKey: 20260101, completedAt: DateTime(2026)));
    await FitnessRepository(target).saveField('weight', 82500, DateTime(2026, 1, 1));
  }

  test('экспорт → импорт в чистую базу: данные совпадают', () async {
    await seed(db);
    final json = await service.exportJson();
    final info = service.validate(json);
    expect(info.schemaVersion, AppDatabase.currentSchemaVersion);
    expect(info.rowCounts['accounts'], 1);

    final other = newTestDb();
    final otherTmp = await Directory.systemTemp.createTemp('mylife_backup_other');
    final otherService = BackupService(other, store: FileBackupStore(() async => otherTmp));
    final safety = await otherService.restore(json);
    expect(safety.name, startsWith('pre_restore_')); // копия перед восстановлением
    expect(File('${otherTmp.path}/backups/${safety.name}').existsSync(), isTrue);
    expect(await accounts(other), ['Kaspi']);
    final tx = (await other.select(other.transactions).get()).single;
    expect(tx.comment, 'Обед');
    expect(tx.date, DateTime(2026, 2, 3));
    expect((await FitnessRepository(other).loadSnapshot()).measurements.single.weight, 82500);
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
    final entry = await service.exportLocal();
    expect(File('${tmp.path}/backups/${entry.name}').existsSync(), isTrue);
    expect((await service.store.list()).map((e) => e.name), contains(entry.name));
    await addAccount(db, 'Лишний');
    await service.restore(await service.store.read(entry));
    expect(await accounts(db), ['Kaspi']);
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
      expect(await accounts(db), ['Kaspi']);
      expect(await db.select(db.transactions).get(), hasLength(1));
    });
  });

  group('веб-хранилище (таблица local_blobs)', () {
    test('копии: сохранить, список, чтение, восстановление, удаление', () async {
      await seed(db);
      final web = BackupService(db, store: DbBackupStore(db));
      final e = await web.exportLocal();
      expect((await web.store.list()).single.name, e.name);
      await addAccount(db, 'Лишний');
      final safety = await web.restore(await web.store.read(e));
      expect(await accounts(db), ['Kaspi']);
      // Копия перед восстановлением тоже в базе и пережила restore.
      expect((await web.store.list()).map((x) => x.name), containsAll([e.name, safety.name]));
      final x = await web.store.toXFile(e);
      expect(utf8.decode(await x.readAsBytes()), await web.store.read(e));
      await web.store.delete(e);
      expect((await web.store.list()).map((x) => x.name), [safety.name]);
      // local_blobs не попадает в JSON-экспорт.
      final tables = (jsonDecode(await web.exportJson()) as Map)['tables'] as Map;
      expect(tables.containsKey('local_blobs'), isFalse);
    });

    test('фото: сохранить, прочитать, удалить; очистка данных удаляет фото, но не копии', () async {
      final repo = FitnessRepository(db, photos: DbPhotoStore(db));
      await repo.addPhoto(XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'p.jpg'));
      final ph = (await db.select(db.progressPhotos).get()).single;
      expect(ph.fileName, endsWith('.jpg'));
      expect(await repo.photos.load(ph.fileName), [1, 2, 3]);
      await DbBackupStore(db).save('keep.json', '{}');
      await db.wipeAllData();
      expect(await repo.photos.load(ph.fileName), isNull);
      expect((await DbBackupStore(db).list()).single.name, 'keep.json');
    });
  });
}
