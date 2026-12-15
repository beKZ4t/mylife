import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/errors/domain_exception.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/fitness/data/fitness_repository.dart';
import 'package:mylife/features/fitness/domain/fitness_calc.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late FitnessRepository repo;
  setUp(() {
    db = newTestDb();
    repo = FitnessRepository(db);
  });
  tearDown(() => db.close());

  group('Единицы', () {
    test('кг и см без double в хранении', () {
      expect(Units.parse('82,5', 1000), 82500);
      expect(Units.parse('82.45', 1000), 82450);
      expect(Units.parse('101,5', 10), 1015);
      expect(Units.parse('abc', 10), isNull);
      expect(Units.format(82450, 1000), '82,5');
      expect(Units.format(82000, 1000), '82');
      expect(Units.format(-1500, 1000), '−1,5');
      expect(Units.kg(82500), '82,5 кг');
    });
  });

  group('Измерения тела', () {
    test('все поля необязательны, но пустой замер запрещён', () async {
      expect(() => repo.saveMeasurement(BodyMeasurementsCompanion(date: Value(DateTime(2026)))),
          throwsA(isA<DomainException>()));
      await repo.saveMeasurement(BodyMeasurementsCompanion(date: Value(DateTime(2026)), waist: const Value(800)));
      expect((await repo.loadSnapshot()).measurements, hasLength(1));
    });

    test('сравнение недель, изменение показателя, ряд для графика', () async {
      await repo.saveMeasurement(BodyMeasurementsCompanion(
          date: Value(DateTime(2026, 1, 1)), weight: const Value(85000), waist: const Value(900)));
      await repo.saveMeasurement(BodyMeasurementsCompanion(
          date: Value(DateTime(2026, 1, 8)), chest: const Value(1000)));
      await repo.saveMeasurement(BodyMeasurementsCompanion(
          date: Value(DateTime(2026, 1, 15)), weight: const Value(83500), waist: const Value(880)));
      final s = await repo.loadSnapshot();
      expect(s.measurements.first.date, DateTime(2026, 1, 15));
      final weight = MeasureField.all.first;
      final (latest, delta) = MeasurementCalc.latestWithChange(s.measurements, weight);
      expect(latest, 83500);
      expect(delta, -1500); // пропуск недели без веса не ломает изменение
      final cmp = MeasurementCalc.compare(s.measurements[0], s.measurements[2]);
      expect(cmp.firstWhere((d) => d.field.key == 'waist').delta, -20);
      expect(cmp.firstWhere((d) => d.field.key == 'chest').delta, isNull);
      expect(MeasurementCalc.series(s.measurements, weight).map((e) => e.$2), [85000, 83500]);
    });

    test('вес: быстрый ввод, ряд за период, подписи', () async {
      await repo.saveField('weight', 84000, DateTime(2026, 1, 1));
      await repo.saveField('weight', 83000, DateTime(2026, 3, 1));
      await repo.saveField('weight', 82500, DateTime(2026, 3, 10));
      await repo.saveField('chest', 980, DateTime(2026, 3, 10)); // тот же день — та же запись
      final list = (await repo.loadSnapshot()).measurements;
      expect(list, hasLength(3));
      final w = MeasureField.byKey('weight');
      expect(MeasurementCalc.series(list, w, from: DateTime(2026, 3, 1)).map((e) => e.$2), [83000, 82500]);
      expect(w.withUnit(82500), '82,5 кг');
      expect([w.signed(-1500), w.signed(500), w.signed(0)], ['−1,5 кг', '+0,5 кг', '0 кг']);
    });

    test('замеры не создаются автоматически', () async {
      await repo.startWorkout();
      expect((await repo.loadSnapshot()).measurements, isEmpty);
    });
  });

  group('Тренировки', () {
    Future<int> exId(String name) async =>
        (await (db.select(db.exerciseLibrary)..where((t) => t.name.equals(name))).getSingle()).id;

    Future<void> setSets(int sessionId, List<(int, int)> sets) async {
      final d = (await repo.loadWorkout(sessionId))!;
      final ex = d.exercises.last;
      // первый подход уже создан при добавлении упражнения
      for (var i = 1; i < sets.length; i++) {
        await repo.addSet(ex.entry.id);
      }
      final fresh = (await repo.loadWorkout(sessionId))!.exercises.last.sets;
      for (var i = 0; i < sets.length; i++) {
        await repo.updateSet(fresh[i].copyWith(weight: sets[i].$1, reps: sets[i].$2));
      }
    }

    test('активная тренировка одна; добавление/удаление подходов; завершение', () async {
      final id = await repo.startWorkout(title: 'Грудь');
      expect(await repo.startWorkout(), id); // повторный старт возвращает активную
      final bench = await exId('Жим лёжа');
      await repo.addExerciseToWorkout(id, bench);
      await setSets(id, [(80000, 10), (85000, 8), (0, 0)]);
      var d = (await repo.loadWorkout(id))!;
      expect(d.exercises.single.sets, hasLength(3));
      await repo.deleteSet(d.exercises.single.sets.last.id);
      d = (await repo.loadWorkout(id))!;
      expect(d.exercises.single.sets, hasLength(2));
      expect(d.totalVolume, 80000 * 10 + 85000 * 8);

      final records = await repo.finishWorkout(id, durationSec: 3600);
      expect(records, isEmpty); // первая тренировка — без «рекордов»-уведомлений
      final s = await repo.loadSnapshot();
      expect(s.activeSession, isNull);
      expect(s.finished.single.durationSec, 3600);
      final h = s.histories[bench]!;
      expect(h.bestWeight, 85000);
      expect(h.last!.workingWeight, 85000);
      expect(h.bestReps, 10);
      final rec = {for (final r in s.records) r.recordType: r.value};
      expect(rec['max_weight'], 85000);
      expect(rec['max_reps'], 10);
      expect(rec['max_session_reps'], 18);
    });

    test('пустые подходы не сохраняются; новый рекорд фиксируется', () async {
      final bench = await exId('Жим лёжа');
      final a = await repo.startWorkout();
      await repo.addExerciseToWorkout(a, bench);
      await setSets(a, [(80000, 5)]);
      await repo.finishWorkout(a);
      final b = await repo.startWorkout();
      await repo.addExerciseToWorkout(b, bench);
      final d = (await repo.loadWorkout(b))!;
      expect(d.exercises.single.sets.single.weight, 80000); // вес подставлен из прошлого раза
      expect(d.exercises.single.sets.single.reps, 0);
      await setSets(b, [(90000, 3), (0, 0)]);
      final records = await repo.finishWorkout(b);
      expect(records.map((r) => r.$2.type), contains('max_weight'));
      final after = (await repo.loadWorkout(b))!;
      expect(after.exercises.single.sets, hasLength(1));
    });

    test('повторить предыдущую тренировку; удаление пересчитывает рекорды', () async {
      final bench = await exId('Жим лёжа');
      final a = await repo.startWorkout(title: 'A');
      await repo.addExerciseToWorkout(a, bench);
      await setSets(a, [(60000, 10), (60000, 9)]);
      await repo.finishWorkout(a);
      final b = await repo.repeatWorkout(a);
      final copy = (await repo.loadWorkout(b))!;
      expect(copy.session.title, 'A');
      expect(copy.session.finishedAt, isNull);
      expect(copy.exercises.single.sets.map((s) => s.reps), [10, 9]);
      expect(() => repo.repeatWorkout(a), throwsA(isA<DomainException>()));
      await repo.updateSet(copy.exercises.single.sets.first.copyWith(weight: 100000));
      await repo.finishWorkout(b);
      var rec = (await repo.loadSnapshot()).records.firstWhere((r) => r.recordType == 'max_weight');
      expect(rec.value, 100000);
      await repo.deleteWorkout(b);
      rec = (await repo.loadSnapshot()).records.firstWhere((r) => r.recordType == 'max_weight');
      expect(rec.value, 60000);
    });

    test('количество тренировок в диапазоне', () async {
      final a = await repo.startWorkout(at: DateTime(2026, 1, 5));
      await repo.finishWorkout(a);
      final s = await repo.loadSnapshot();
      expect(WorkoutCalc.countInRange(s.sessions, DateTime(2026, 1, 5), DateTime(2026, 1, 12)), 1);
      expect(WorkoutCalc.countInRange(s.sessions, DateTime(2026, 1, 6), DateTime(2026, 1, 12)), 0);
    });
  });

  group('Подтягивания', () {
    test('повторения по подходам, собственный и доп. вес, резинка, сумма', () async {
      final pull = (await (db.select(db.exerciseLibrary)..where((t) => t.kind.equals('pullup'))).getSingle()).id;
      final id = await repo.startWorkout();
      await repo.addExerciseToWorkout(id, pull, bodyWeight: 80000);
      final e = (await repo.loadWorkout(id))!.exercises.single;
      await repo.addSet(e.entry.id);
      await repo.addSet(e.entry.id);
      final sets = (await repo.loadWorkout(id))!.exercises.single.sets;
      await repo.updateSet(sets[0].copyWith(reps: 12));
      await repo.updateSet(sets[1].copyWith(reps: 8, weight: 10000));
      await repo.updateSet(sets[2].copyWith(reps: 6, band: const Value('красная')));
      await repo.finishWorkout(id);
      final h = (await repo.loadSnapshot()).histories[pull]!;
      final st = h.last!;
      expect(st.sets.length, 3);
      expect(st.totalReps, 26);
      expect(st.bodyWeight, 80000);
      expect(st.maxAddedWeight, 10000);
      expect(st.usedBand, isTrue);
      expect(h.bestReps, 12);
      expect(h.bestSessionReps, 26);
    });
  });
}
