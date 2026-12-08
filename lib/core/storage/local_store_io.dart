import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/database/app_database.dart';
import 'local_store.dart';

PhotoStore createPhotoStore(AppDatabase db) => FilePhotoStore(getApplicationDocumentsDirectory);
BackupStore createBackupStore(AppDatabase db) => FileBackupStore(getApplicationDocumentsDirectory);

Future<Directory> _subdir(Future<Directory> Function() root, String name) async {
  final dir = Directory(p.join((await root()).path, name));
  if (!dir.existsSync()) dir.createSync(recursive: true);
  return dir;
}

/// Фото — файлы в Documents/progress_photos.
class FilePhotoStore implements PhotoStore {
  FilePhotoStore(this.root);
  final Future<Directory> Function() root;

  Future<Directory> get _dir => _subdir(root, 'progress_photos');

  @override
  Future<String> save(XFile source) async {
    final name = photoFileName(source.name.isEmpty ? source.path : source.name);
    await source.saveTo(p.join((await _dir).path, name));
    return name;
  }

  @override
  Future<Uint8List?> load(String name) async {
    final f = File(p.join((await _dir).path, name));
    return f.existsSync() ? f.readAsBytes() : null;
  }

  @override
  Future<void> delete(String name) async {
    try {
      final f = File(p.join((await _dir).path, name));
      if (f.existsSync()) await f.delete();
    } catch (_) {
      // Файла уже нет — не ошибка.
    }
  }
}

/// Копии — файлы в Documents/backups (видны в «Файлах» iOS).
class FileBackupStore implements BackupStore {
  FileBackupStore(this.root);
  final Future<Directory> Function() root;

  Future<Directory> get _dir => _subdir(root, 'backups');

  BackupEntry _entry(File f) {
    final st = f.statSync();
    return BackupEntry(name: p.basename(f.path), modified: st.modified, size: st.size);
  }

  Future<File> _file(BackupEntry e) async => File(p.join((await _dir).path, e.name));

  @override
  Future<BackupEntry> save(String name, String json) async {
    final f = File(p.join((await _dir).path, name));
    await f.writeAsString(json);
    return _entry(f);
  }

  @override
  Future<List<BackupEntry>> list() async {
    final files = (await _dir).listSync().whereType<File>().where((f) => f.path.endsWith('.json'));
    return [for (final f in files) _entry(f)]..sort((a, b) => b.modified.compareTo(a.modified));
  }

  @override
  Future<String> read(BackupEntry entry) async => (await _file(entry)).readAsString();

  @override
  Future<void> delete(BackupEntry entry) async => (await _file(entry)).delete();

  @override
  Future<XFile> toXFile(BackupEntry entry) async =>
      XFile((await _file(entry)).path, mimeType: 'application/json');
}
