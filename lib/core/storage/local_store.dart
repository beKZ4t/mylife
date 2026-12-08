import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:drift/drift.dart';

import '../../data/database/app_database.dart';

// Платформенные реализации: на iOS — файлы, в вебе — таблица local_blobs.
export 'local_store_io.dart' if (dart.library.js_interop) 'local_store_web.dart';

/// Хранилище фото прогресса. В базе хранится только имя файла.
abstract class PhotoStore {
  /// Сохраняет фото и возвращает его имя.
  Future<String> save(XFile source);
  Future<Uint8List?> load(String name);
  Future<void> delete(String name);
}

/// Локальная резервная копия (файл на iOS, запись в базе в вебе).
class BackupEntry {
  const BackupEntry({required this.name, required this.modified, required this.size});
  final String name;
  final DateTime modified;
  final int size;
}

/// Хранилище локальных резервных копий.
abstract class BackupStore {
  Future<BackupEntry> save(String name, String json);
  Future<List<BackupEntry>> list();
  Future<String> read(BackupEntry entry);
  Future<void> delete(BackupEntry entry);

  /// Файл для «Поделиться» / скачивания.
  Future<XFile> toXFile(BackupEntry entry);
}

String photoFileName(String sourceName) {
  final dot = sourceName.lastIndexOf('.');
  final ext = dot >= 0 && sourceName.length - dot <= 5 ? sourceName.substring(dot) : '.jpg';
  return 'photo_${DateTime.now().microsecondsSinceEpoch}$ext';
}

/// Фото в таблице local_blobs (веб-версия).
class DbPhotoStore implements PhotoStore {
  DbPhotoStore(this.db);
  final AppDatabase db;

  @override
  Future<String> save(XFile source) async {
    final name = photoFileName(source.name);
    await db.into(db.localBlobs).insert(LocalBlobsCompanion.insert(
        name: name, kind: 'photo', data: await source.readAsBytes(), createdAt: DateTime.now()));
    return name;
  }

  @override
  Future<Uint8List?> load(String name) async {
    final row = await (db.select(db.localBlobs)..where((t) => t.name.equals(name))).getSingleOrNull();
    return row?.data;
  }

  @override
  Future<void> delete(String name) =>
      (db.delete(db.localBlobs)..where((t) => t.name.equals(name))).go();
}

/// Резервные копии в таблице local_blobs (веб-версия).
class DbBackupStore implements BackupStore {
  DbBackupStore(this.db);
  final AppDatabase db;

  @override
  Future<BackupEntry> save(String name, String json) async {
    final bytes = utf8.encode(json);
    final now = DateTime.now();
    await db.into(db.localBlobs).insertOnConflictUpdate(
        LocalBlobsCompanion.insert(name: name, kind: 'backup', data: bytes, createdAt: now));
    return BackupEntry(name: name, modified: now, size: bytes.length);
  }

  @override
  Future<List<BackupEntry>> list() async {
    final size = db.localBlobs.data.length;
    final q = db.selectOnly(db.localBlobs)
      ..addColumns([db.localBlobs.name, db.localBlobs.createdAt, size])
      ..where(db.localBlobs.kind.equals('backup'))
      ..orderBy([OrderingTerm.desc(db.localBlobs.createdAt)]);
    return [
      for (final r in await q.get())
        BackupEntry(
            name: r.read(db.localBlobs.name)!,
            modified: r.read(db.localBlobs.createdAt)!,
            size: r.read(size) ?? 0),
    ];
  }

  Future<Uint8List> _bytes(BackupEntry e) async {
    final row = await (db.select(db.localBlobs)..where((t) => t.name.equals(e.name))).getSingleOrNull();
    if (row == null) throw StateError('Копия ${e.name} не найдена');
    return row.data;
  }

  @override
  Future<String> read(BackupEntry entry) async => utf8.decode(await _bytes(entry));

  @override
  Future<void> delete(BackupEntry entry) =>
      (db.delete(db.localBlobs)..where((t) => t.name.equals(entry.name))).go();

  @override
  Future<XFile> toXFile(BackupEntry entry) async =>
      XFile.fromData(await _bytes(entry), name: entry.name, mimeType: 'application/json');
}
