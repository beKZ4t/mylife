import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/errors/domain_exception.dart';
import 'package:mylife/core/utils/dates.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/habits/data/habits_repository.dart';
import 'package:mylife/features/habits/domain/habit_calc.dart';

import 'helpers.dart';

Habit habit({String schedule = 'daily', int weekdays = 127, DateTime? created}) => Habit(
      id: 1,
      name: 'H',
      icon: 'check',
      scheduleType: schedule,
      weekdays: weekdays,
      archived: false,
      createdAt: created ?? DateTime(2026, 1, 1),
      sortOrder: 0,
    );

Set<int> keys(List<DateTime> days) => days.map(Dates.key).toSet();

void main() {
  // 2026-01-05 — понедельник.
  final mon = DateTime(2026, 1, 5);
  DateTime d(int offset) => mon.add(Duration(days: offset));

  group('Ежедневная привычка', () {
    test('серия считается подряд; сегодня без отметки не обнуляет', () {
      final h = habit();
      final done = keys([d(0), d(1), d(2)]);
      expect(HabitCalc.currentStreak(h, done, d(2)), 3);
      expect(HabitCalc.currentStreak(h, done, d(3)), 3);
      expect(HabitCalc.currentStreak(h, done, d(4)), 0); // вчера пропущено
    });

    test('лучшая серия', () {
      final h = habit();
      expect(HabitCalc.bestStreak(h, keys([d(0), d(1), d(3), d(4), d(5)])), 3);
      expect(HabitCalc.bestStreak(h, {}), 0);
    });
  });

  group('Недельное расписание', () {
    final monWedFri = HabitCalc.bit(1) | HabitCalc.bit(3) | HabitCalc.bit(5);

    test('незапланированные дни не прерывают серию', () {
      final h = habit(schedule: 'weekly', weekdays: monWedFri);
      expect(HabitCalc.isScheduled(h, d(0)), isTrue);
      expect(HabitCalc.isScheduled(h, d(1)), isFalse);
      final done = keys([d(0), d(2), d(4)]);
      expect(HabitCalc.currentStreak(h, done, d(6)), 3); // вс
      expect(HabitCalc.bestStreak(h, done), 3);
    });

    test('процент выполнения считает только запланированные дни после создания', () {
      final h = habit(schedule: 'weekly', weekdays: monWedFri, created: d(2));
      final (done, scheduled) = HabitCalc.completion(h, keys([d(2)]), d(0), d(6));
      expect(scheduled, 2); // ср, пт (пн — до создания)
      expect(done, 1);
    });

    test('подпись расписания', () {
      expect(HabitCalc.scheduleLabel(habit(schedule: 'weekly', weekdays: monWedFri)), 'Пн, Ср, Пт');
      expect(HabitCalc.scheduleLabel(habit()), 'Каждый день');
    });
  });

  group('Репозиторий', () {
    late AppDatabase db;
    late HabitsRepository repo;
    setUp(() {
      db = newTestDb();
      repo = HabitsRepository(db);
    });
    tearDown(() => db.close());

    test('отметка — переключатель, без дубликатов; будущее запрещено', () async {
      final id = await repo.addHabit(name: 'Вода');
      final today = Dates.today();
      expect(await repo.toggle(id, today), isTrue);
      var s = await repo.loadSnapshot();
      expect(s.todayProgress(today), (1, 1));
      expect(s.habits.single.stats.currentStreak, 1);
      expect(await repo.toggle(id, today), isFalse);
      s = await repo.loadSnapshot();
      expect(s.todayProgress(today), (0, 1));
      expect(() => repo.toggle(id, today.add(const Duration(days: 1))), throwsA(isA<DomainException>()));
    });

    test('недельная привычка без дней — ошибка; удаление каскадно', () async {
      expect(() => repo.addHabit(name: 'X', scheduleType: 'weekly', weekdays: 0), throwsA(isA<DomainException>()));
      final id = await repo.addHabit(name: 'Чтение');
      await repo.toggle(id, Dates.today());
      await repo.deleteHabit(id);
      expect(await db.select(db.habitCompletions).get(), isEmpty);
    });
  });
}
