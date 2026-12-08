import '../../data/database/app_database.dart';
import 'local_store.dart';

/// В вебе файловой системы нет — всё хранится в базе (IndexedDB/OPFS).
PhotoStore createPhotoStore(AppDatabase db) => DbPhotoStore(db);
BackupStore createBackupStore(AppDatabase db) => DbBackupStore(db);
