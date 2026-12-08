import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mylife/data/database/app_database.dart';

/// Новая пустая база в памяти (со справочниками) для каждого теста.
AppDatabase newTestDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}
