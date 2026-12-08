import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/errors/domain_exception.dart';
import '../../../data/database/app_database.dart';

class BackupInfo {
  const BackupInfo({
    required this.schemaVersion,
    required this.formatVersion,
    required this.exportedAt,
    required this.rowCounts,
  });
  final int schemaVersion;
  final int formatVersion;
  final DateTime? exportedAt;
  final Map<String, int> rowCounts;

  int get totalRows => rowCounts.values.fold(0, (a, b) => a + b);
}

/// Экспорт/импорт всех данных в JSON.
/// Формат: {app, format, formatVersion, schemaVersion, exportedAt, tables{}}.
/// Фотографии прогресса (файлы) в JSON не входят — только записи о них.
class BackupService {
  BackupService(this.db, {Future<Directory> Function()? documentsDir})
      : _documentsDir = documentsDir ?? getApplicationDocumentsDirectory;

  final AppDatabase db;
  final Future<Directory> Function() _documentsDir;

  static const appId = 'MyLife';
  static const formatId = 'mylife-backup';
  static const formatVersion = 1;

  Future<Map<String, dynamic>> exportMap() async {
    final tables = <String, dynamic>{};
    for (final t in db.tablesInInsertOrder) {
      final rows = await db.customSelect('SELECT * FROM "${t.actualTableName}"',
          readsFrom: {t}).get();
      tables[t.actualTableName] = [for (final r in rows) r.data];
    }
    return {
      'app': appId,
      'format': formatId,
      'formatVersion': formatVersion,
      'schemaVersion': db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    };
  }

  Future<String> exportJson() async =>
      const JsonEncoder.withIndent(' ').convert(await exportMap());

  Future<Directory> backupsDir() async {
    final dir = Directory(p.join((await _documentsDir()).path, 'backups'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<File> exportToFile({String prefix = 'mylife_backup'}) async {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}';
    final f = File(p.join((await backupsDir()).path, '${prefix}_$stamp.json'));
    await f.writeAsString(await exportJson());
    return f;
  }

  /// Проверка формата и версии. Бросает [DomainException] с понятным текстом.
  BackupInfo validate(String json) {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } catch (_) {
      throw DomainException('Файл не является корректным JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      throw DomainException('Неверная структура файла');
    }
    if (decoded['app'] != appId || decoded['format'] != formatId) {
      throw DomainException('Это не резервная копия MyLife');
    }
    final fv = decoded['formatVersion'];
    final sv = decoded['schemaVersion'];
    if (fv is! int || sv is! int) {
      throw DomainException('В файле нет версии формата');
    }
    if (fv > formatVersion) {
      throw DomainException(
          'Копия создана более новой версией приложения (формат $fv)');
    }
    if (sv > db.schemaVersion) {
      throw DomainException(
          'Копия создана с более новой схемой базы ($sv > ${db.schemaVersion}). Обновите приложение.');
    }
    final tables = decoded['tables'];
    if (tables is! Map<String, dynamic>) {
      throw DomainException('В файле нет таблиц');
    }
    final known = {
      for (final t in db.tablesInInsertOrder)
        t.actualTableName: t.$columns.map((c) => c.name).toSet()
    };
    final counts = <String, int>{};
    for (final e in tables.entries) {
      final cols = known[e.key];
      if (cols == null) throw DomainException('Неизвестная таблица: ${e.key}');
      final rows = e.value;
      if (rows is! List) throw DomainException('Таблица ${e.key} повреждена');
      for (final r in rows) {
        if (r is! Map<String, dynamic>) {
          throw DomainException('Запись в ${e.key} повреждена');
        }
        for (final k in r.keys) {
          if (!cols.contains(k)) {
            throw DomainException('Неизвестное поле ${e.key}.$k');
          }
        }
      }
      counts[e.key] = rows.length;
    }
    final exported = decoded['exportedAt'];
    return BackupInfo(
      schemaVersion: sv,
      formatVersion: fv,
      exportedAt: exported is String ? DateTime.tryParse(exported)?.toLocal() : null,
      rowCounts: counts,
    );
  }

  /// Восстановление. Перед заменой данных автоматически сохраняет текущие
  /// данные в файл (возвращается). Всё выполняется в одной транзакции:
  /// при любой ошибке данные остаются прежними.
  Future<File> restore(String json) async {
    validate(json);
    final safety = await exportToFile(prefix: 'pre_restore');
    final data = jsonDecode(json) as Map<String, dynamic>;
    final tables = data['tables'] as Map<String, dynamic>;

    await db.transaction(() async {
      for (final t in db.tablesInInsertOrder.reversed) {
        await db.customStatement('DELETE FROM "${t.actualTableName}"');
      }
      for (final t in db.tablesInInsertOrder) {
        final rows = (tables[t.actualTableName] as List?) ?? const [];
        for (final r in rows.cast<Map<String, dynamic>>()) {
          if (r.isEmpty) continue;
          final cols = r.keys.toList();
          final sql = 'INSERT INTO "${t.actualTableName}" '
              '(${cols.map((c) => '"$c"').join(', ')}) VALUES '
              '(${List.filled(cols.length, '?').join(', ')})';
          await db.customInsert(sql,
              variables: [for (final c in cols) _variable(r[c])],
              updates: {t});
        }
      }
      // Справочники могли отсутствовать в старой копии.
      final cats = await db.select(db.categories).get();
      if (cats.isEmpty) await db.seedReferenceData();
      final problems = await db.checkIntegrity();
      if (problems.isNotEmpty) {
        throw DomainException(
            'Копия содержит нарушения целостности: ${problems.first}');
      }
    });
    // Обновить все подписки на таблицы.
    db.notifyUpdates({
      for (final t in db.tablesInInsertOrder) TableUpdate.onTable(t)
    });
    return safety;
  }

  static Variable<Object> _variable(Object? v) {
    if (v == null) return const Variable(null);
    if (v is int) return Variable<int>(v);
    if (v is double) return Variable<double>(v);
    if (v is bool) return Variable<int>(v ? 1 : 0);
    if (v is String) return Variable<String>(v);
    throw DomainException('Неподдерживаемое значение в копии: $v');
  }
}
