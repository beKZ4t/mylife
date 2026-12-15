import 'package:cross_file/cross_file.dart';
import 'package:drift/drift.dart';

import '../../../data/database/app_database.dart';
import '../../../core/errors/domain_exception.dart';
import '../../../core/storage/local_store.dart';
import '../domain/fitness_calc.dart';

class WorkoutExerciseView {
  WorkoutExerciseView(this.entry, this.exercise, this.sets);
  final WorkoutExercise entry;
  final ExerciseDef exercise;
  final List<WorkoutSet> sets;
}

class WorkoutDetail {
  WorkoutDetail(this.session, this.exercises);
  final WorkoutSession session;
  final List<WorkoutExerciseView> exercises;

  int get totalSets => exercises.fold(0, (a, e) => a + e.sets.length);
  int get totalVolume => exercises.fold(
      0, (a, e) => a + e.sets.fold(0, (b, s) => b + s.weight * s.reps));
}

class FitnessSnapshot {
  FitnessSnapshot({
    required this.measurements,
    required this.sessions,
    required this.exercises,
    required this.records,
    required this.histories,
    required this.photos,
  });

  /// От новых к старым.
  final List<BodyMeasurement> measurements;

  /// От новых к старым.
  final List<WorkoutSession> sessions;
  final List<ExerciseDef> exercises;
  final List<ExerciseRecord> records;

  /// exerciseId -> история по завершённым тренировкам.
  final Map<int, ExerciseHistory> histories;
  final List<ProgressPhoto> photos;

  WorkoutSession? get activeSession {
    for (final s in sessions) {
      if (s.finishedAt == null) return s;
    }
    return null;
  }

  List<WorkoutSession> get finished =>
      sessions.where((s) => s.finishedAt != null).toList();

  WorkoutSession? get lastFinished {
    for (final s in sessions) {
      if (s.finishedAt != null) return s;
    }
    return null;
  }

  ExerciseDef? exercise(int id) {
    for (final e in exercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  ExerciseDef? get pullupExercise {
    for (final e in exercises) {
      if (e.kind == 'pullup') return e;
    }
    return null;
  }
}

class FitnessRepository {
  FitnessRepository(this.db, {PhotoStore? photos}) : photos = photos ?? createPhotoStore(db);
  final AppDatabase db;

  /// Файлы фото: на iOS — папка приложения, в вебе — база.
  final PhotoStore photos;

  List<TableInfo<Table, dynamic>> get watchedTables => [
        db.bodyMeasurements,
        db.progressPhotos,
        db.exerciseLibrary,
        db.workoutSessions,
        db.workoutExercises,
        db.workoutSets,
        db.exerciseRecords,
      ];

  Future<FitnessSnapshot> loadSnapshot() async {
    final measurements = await (db.select(db.bodyMeasurements)
          ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
        .get();
    final sessions = await (db.select(db.workoutSessions)
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
    final exercises = await (db.select(db.exerciseLibrary)
          ..orderBy([(t) => OrderingTerm.desc(t.isDefault), (t) => OrderingTerm.asc(t.name)]))
        .get();
    final records = await db.select(db.exerciseRecords).get();
    final photos = await (db.select(db.progressPhotos)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final entries = await db.select(db.workoutExercises).get();
    final sets = await (db.select(db.workoutSets)
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex), (t) => OrderingTerm.asc(t.id)]))
        .get();

    final sessionById = {for (final s in sessions) s.id: s};
    final setsByEntry = <int, List<WorkoutSet>>{};
    for (final s in sets) {
      setsByEntry.putIfAbsent(s.workoutExerciseId, () => []).add(s);
    }
    final byExercise = <int, List<ExerciseSessionStats>>{};
    for (final e in entries) {
      final session = sessionById[e.sessionId];
      if (session == null || session.finishedAt == null) continue;
      byExercise.putIfAbsent(e.exerciseId, () => []).add(ExerciseSessionStats(
            sessionId: session.id,
            date: session.startedAt,
            sets: setsByEntry[e.id] ?? const [],
            bodyWeight: e.bodyWeight,
          ));
    }
    final histories = <int, ExerciseHistory>{};
    byExercise.forEach((k, v) {
      v.sort((a, b) => a.date.compareTo(b.date));
      histories[k] = ExerciseHistory(v);
    });

    return FitnessSnapshot(
      measurements: measurements,
      sessions: sessions,
      exercises: exercises,
      records: records,
      histories: histories,
      photos: photos,
    );
  }

  List<TableInfo<Table, dynamic>> get workoutTables => [
        db.workoutSessions,
        db.workoutExercises,
        db.workoutSets,
        db.exerciseLibrary,
      ];

  Future<WorkoutDetail?> loadWorkout(int sessionId) async {
    final session = await (db.select(db.workoutSessions)
          ..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull();
    if (session == null) return null;
    final entries = await (db.select(db.workoutExercises)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex), (t) => OrderingTerm.asc(t.id)]))
        .get();
    final views = <WorkoutExerciseView>[];
    for (final e in entries) {
      final ex = await (db.select(db.exerciseLibrary)
            ..where((t) => t.id.equals(e.exerciseId)))
          .getSingle();
      final sets = await (db.select(db.workoutSets)
            ..where((t) => t.workoutExerciseId.equals(e.id))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex), (t) => OrderingTerm.asc(t.id)]))
          .get();
      views.add(WorkoutExerciseView(e, ex, sets));
    }
    return WorkoutDetail(session, views);
  }

  // ------------------------------ Measurements -------------------------------

  Future<int> saveMeasurement(BodyMeasurementsCompanion m) async {
    final values = [
      m.weight, m.chest, m.waist, m.belly, m.shoulders, m.armRight, m.armLeft,
      m.forearm, m.hips, m.legRight, m.legLeft, m.calves,
      m.neck, m.lowerBelly, m.forearmLeft, m.forearmRight, m.calfLeft, m.calfRight,
      m.back, m.backWidth, m.triceps, m.glutes, m.hamstring,
    ];
    final any = values.any((v) => v.present && v.value != null);
    if (!any) throw DomainException('Заполните хотя бы один показатель');
    for (final v in values) {
      if (v.present && v.value != null && v.value! <= 0) {
        throw DomainException('Значения должны быть больше нуля');
      }
    }
    if (m.id.present) {
      await (db.update(db.bodyMeasurements)..where((t) => t.id.equals(m.id.value)))
          .write(m);
      return m.id.value;
    }
    return db.into(db.bodyMeasurements).insert(m);
  }

  /// Сохраняет один показатель. Если за этот день уже есть замер, дополняет
  /// его, а не создаёт второй: иначе сравнение замеров по датам развалится.
  Future<int> saveField(String key, int value, DateTime date) async {
    if (value <= 0) throw DomainException('Значения должны быть больше нуля');
    final table = db.bodyMeasurements;
    final name = key.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
    final column = table.columnsByName[name];
    if (column == null) throw DomainException('Неизвестный показатель: $key');
    final row = {column.name: Variable<int>(value)};
    final day = DateTime(date.year, date.month, date.day);
    return db.transaction(() async {
      final same = await (db.select(table)
            ..where((t) =>
                t.date.isBiggerOrEqualValue(day) &
                t.date.isSmallerThanValue(DateTime(day.year, day.month, day.day + 1)))
            ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .getSingleOrNull();
      if (same == null) {
        return db.into(table).insert(RawValuesInsertable({...row, table.date.name: Variable<DateTime>(day)}));
      }
      await (db.update(table)..where((t) => t.id.equals(same.id))).write(RawValuesInsertable(row));
      return same.id;
    });
  }

  Future<void> deleteMeasurement(int id) async {
    final photos = await (db.select(db.progressPhotos)
          ..where((t) => t.measurementId.equals(id)))
        .get();
    for (final ph in photos) {
      await this.photos.delete(ph.fileName);
    }
    await (db.delete(db.bodyMeasurements)..where((t) => t.id.equals(id))).go();
  }

  // --------------------------------- Photos ----------------------------------

  Future<void> addPhoto(XFile source, {int? measurementId, DateTime? date}) async {
    final name = await photos.save(source);
    await db.into(db.progressPhotos).insert(ProgressPhotosCompanion.insert(
        measurementId: Value(measurementId),
        date: date ?? DateTime.now(),
        fileName: name));
  }

  Future<void> deletePhoto(ProgressPhoto photo) async {
    await photos.delete(photo.fileName);
    await (db.delete(db.progressPhotos)..where((t) => t.id.equals(photo.id))).go();
  }

  // -------------------------------- Exercises --------------------------------

  Future<int> addExercise(String name, {String kind = 'strength', String? group}) async {
    if (name.trim().isEmpty) throw DomainException('Укажите название');
    final existing = await (db.select(db.exerciseLibrary)
          ..where((t) => t.name.equals(name.trim())))
        .getSingleOrNull();
    if (existing != null) return existing.id;
    return db.into(db.exerciseLibrary).insert(ExerciseLibraryCompanion.insert(
        name: name.trim(), kind: Value(kind), muscleGroup: Value(group)));
  }

  Future<void> deleteExercise(int id) async {
    final used = await (db.select(db.workoutExercises)
          ..where((t) => t.exerciseId.equals(id)))
        .get();
    if (used.isNotEmpty) {
      throw DomainException('Упражнение используется в тренировках');
    }
    await (db.delete(db.exerciseLibrary)..where((t) => t.id.equals(id))).go();
  }

  // --------------------------------- Workouts --------------------------------

  Future<int> startWorkout({String? title, String type = 'strength', DateTime? at}) async {
    final active = await (db.select(db.workoutSessions)
          ..where((t) => t.finishedAt.isNull()))
        .getSingleOrNull();
    if (active != null) return active.id;
    return db.into(db.workoutSessions).insert(WorkoutSessionsCompanion.insert(
        title: (title == null || title.trim().isEmpty) ? 'Тренировка' : title.trim(),
        type: Value(type),
        startedAt: at ?? DateTime.now()));
  }

  Future<void> updateSession(WorkoutSession s) =>
      db.update(db.workoutSessions).replace(s);

  Future<int> addExerciseToWorkout(int sessionId, int exerciseId,
      {int? bodyWeight}) async {
    final count = await (db.select(db.workoutExercises)
          ..where((t) => t.sessionId.equals(sessionId)))
        .get();
    final id = await db.into(db.workoutExercises).insert(
        WorkoutExercisesCompanion.insert(
            sessionId: sessionId,
            exerciseId: exerciseId,
            orderIndex: Value(count.length),
            bodyWeight: Value(bodyWeight)));
    // Сразу один подход, с весом из прошлой тренировки (если была).
    final prev = await _lastSetFor(exerciseId, excludeSession: sessionId);
    await addSet(id, weight: prev?.weight ?? 0, reps: 0,
        band: prev?.band);
    return id;
  }

  Future<WorkoutSet?> _lastSetFor(int exerciseId, {int? excludeSession}) async {
    final q = db.select(db.workoutSets).join([
      innerJoin(db.workoutExercises,
          db.workoutExercises.id.equalsExp(db.workoutSets.workoutExerciseId)),
      innerJoin(db.workoutSessions,
          db.workoutSessions.id.equalsExp(db.workoutExercises.sessionId)),
    ])
      ..where(db.workoutExercises.exerciseId.equals(exerciseId) &
          db.workoutSessions.finishedAt.isNotNull())
      ..orderBy([
        OrderingTerm.desc(db.workoutSessions.startedAt),
        OrderingTerm.asc(db.workoutSets.orderIndex)
      ])
      ..limit(1);
    final row = await q.getSingleOrNull();
    return row?.readTable(db.workoutSets);
  }

  Future<void> removeExerciseFromWorkout(int workoutExerciseId) =>
      (db.delete(db.workoutExercises)..where((t) => t.id.equals(workoutExerciseId)))
          .go();

  Future<void> updateWorkoutExercise(WorkoutExercise e) =>
      db.update(db.workoutExercises).replace(e);

  Future<int> addSet(int workoutExerciseId,
      {int weight = 0, int reps = 0, int? restSec, String? band}) async {
    final existing = await (db.select(db.workoutSets)
          ..where((t) => t.workoutExerciseId.equals(workoutExerciseId)))
        .get();
    return db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
        workoutExerciseId: workoutExerciseId,
        orderIndex: Value(existing.length),
        weight: Value(weight),
        reps: Value(reps),
        restSec: Value(restSec),
        band: Value(band)));
  }

  Future<void> updateSet(WorkoutSet s) {
    if (s.reps < 0 || s.weight < 0) {
      throw DomainException('Значения не могут быть отрицательными');
    }
    return db.update(db.workoutSets).replace(s);
  }

  Future<void> deleteSet(int id) =>
      (db.delete(db.workoutSets)..where((t) => t.id.equals(id))).go();

  /// Завершает тренировку: фиксирует длительность, удаляет пустые подходы,
  /// пересчитывает личные рекорды. Возвращает новые рекорды.
  Future<List<(ExerciseDef, PersonalRecordCandidate)>> finishWorkout(int sessionId,
      {int? durationSec}) async {
    return db.transaction(() async {
      final session = await (db.select(db.workoutSessions)
            ..where((t) => t.id.equals(sessionId)))
          .getSingle();
      final now = DateTime.now();
      final duration = durationSec ?? now.difference(session.startedAt).inSeconds;
      final entries = await (db.select(db.workoutExercises)
            ..where((t) => t.sessionId.equals(sessionId)))
          .get();
      for (final e in entries) {
        await (db.delete(db.workoutSets)
              ..where((t) => t.workoutExerciseId.equals(e.id) & t.reps.equals(0)))
            .go();
        final left = await (db.select(db.workoutSets)
              ..where((t) => t.workoutExerciseId.equals(e.id)))
            .get();
        if (left.isEmpty) {
          await (db.delete(db.workoutExercises)..where((t) => t.id.equals(e.id))).go();
        }
      }
      await (db.update(db.workoutSessions)..where((t) => t.id.equals(sessionId)))
          .write(WorkoutSessionsCompanion(
              finishedAt: Value(now), durationSec: Value(duration < 0 ? 0 : duration)));
      return _updateRecords(sessionId, now);
    });
  }

  Future<List<(ExerciseDef, PersonalRecordCandidate)>> _updateRecords(
      int sessionId, DateTime at) async {
    final result = <(ExerciseDef, PersonalRecordCandidate)>[];
    final detail = await loadWorkout(sessionId);
    if (detail == null) return result;
    for (final ex in detail.exercises) {
      final stats = ExerciseSessionStats(
          sessionId: sessionId,
          date: detail.session.startedAt,
          sets: ex.sets,
          bodyWeight: ex.entry.bodyWeight);
      final existing = await (db.select(db.exerciseRecords)
            ..where((t) => t.exerciseId.equals(ex.exercise.id)))
          .get();
      final map = {for (final r in existing) r.recordType: r.value};
      final fresh = WorkoutCalc.newRecords(WorkoutCalc.candidates(stats), map);
      for (final r in fresh) {
        await db.into(db.exerciseRecords).insert(
              ExerciseRecordsCompanion.insert(
                  exerciseId: ex.exercise.id,
                  recordType: r.type,
                  value: r.value,
                  sessionId: Value(sessionId),
                  achievedAt: at),
              onConflict: DoUpdate(
                  (old) => ExerciseRecordsCompanion(
                      value: Value(r.value),
                      sessionId: Value(sessionId),
                      achievedAt: Value(at)),
                  target: [db.exerciseRecords.exerciseId, db.exerciseRecords.recordType]),
            );
        // Первая тренировка — это не «рекорд» для уведомления пользователя.
        if (map.containsKey(r.type)) result.add((ex.exercise, r));
      }
    }
    return result;
  }

  /// Удаление тренировки с пересчётом рекордов по всем упражнениям из неё.
  Future<void> deleteWorkout(int sessionId) async {
    await db.transaction(() async {
      final entries = await (db.select(db.workoutExercises)
            ..where((t) => t.sessionId.equals(sessionId)))
          .get();
      await (db.delete(db.workoutSessions)..where((t) => t.id.equals(sessionId)))
          .go();
      for (final id in entries.map((e) => e.exerciseId).toSet()) {
        await rebuildRecords(id);
      }
    });
  }

  /// Полный пересчёт рекордов упражнения по всем завершённым тренировкам.
  Future<void> rebuildRecords(int exerciseId) async {
    await (db.delete(db.exerciseRecords)
          ..where((t) => t.exerciseId.equals(exerciseId)))
        .go();
    final snap = await loadSnapshot();
    final history = snap.histories[exerciseId];
    if (history == null) return;
    final best = <String, (int, int, DateTime)>{};
    for (final s in history.sessions) {
      for (final c in WorkoutCalc.candidates(s)) {
        final cur = best[c.type];
        if (cur == null || c.value > cur.$1) best[c.type] = (c.value, s.sessionId, s.date);
      }
    }
    for (final e in best.entries) {
      await db.into(db.exerciseRecords).insert(ExerciseRecordsCompanion.insert(
          exerciseId: exerciseId,
          recordType: e.key,
          value: e.value.$1,
          sessionId: Value(e.value.$2),
          achievedAt: e.value.$3));
    }
  }

  /// «Повторить предыдущую тренировку»: копирует упражнения и подходы
  /// последней завершённой тренировки в новую активную.
  Future<int> repeatWorkout(int sourceSessionId) async {
    return db.transaction(() async {
      final active = await (db.select(db.workoutSessions)
            ..where((t) => t.finishedAt.isNull()))
          .getSingleOrNull();
      if (active != null) {
        throw DomainException('Сначала завершите текущую тренировку');
      }
      final src = await loadWorkout(sourceSessionId);
      if (src == null) throw DomainException('Тренировка не найдена');
      final id = await db.into(db.workoutSessions).insert(
          WorkoutSessionsCompanion.insert(
              title: src.session.title,
              type: Value(src.session.type),
              startedAt: DateTime.now()));
      var order = 0;
      for (final ex in src.exercises) {
        final entryId = await db.into(db.workoutExercises).insert(
            WorkoutExercisesCompanion.insert(
                sessionId: id,
                exerciseId: ex.exercise.id,
                orderIndex: Value(order++),
                bodyWeight: Value(ex.entry.bodyWeight)));
        var i = 0;
        for (final s in ex.sets) {
          await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
              workoutExerciseId: entryId,
              orderIndex: Value(i++),
              weight: Value(s.weight),
              reps: Value(s.reps),
              restSec: Value(s.restSec),
              band: Value(s.band)));
        }
      }
      return id;
    });
  }
}
