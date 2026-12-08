import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/utils/dates.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/calendar/domain/calendar_builder.dart';
import 'package:mylife/features/finance/data/finance_repository.dart';
import 'package:mylife/features/fitness/data/fitness_repository.dart';
import 'package:mylife/features/goals/data/goals_repository.dart';
import 'package:mylife/features/goals/domain/goal_calc.dart';
import 'package:mylife/features/tasks/data/tasks_repository.dart';
import 'package:mylife/features/tasks/domain/task_calc.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = newTestDb());
  tearDown(() => db.close());

  test('цели: прогресс (в т.ч. убывающая цель), история, достижение', () async {
    final repo = GoalsRepository(db);
    final id = await repo.addGoal(GoalsCompanion.insert(
        title: 'Сбросить вес', category: 'health', startDate: DateTime(2026, 1, 1),
        deadline: Value(DateTime(2026, 12, 31)), startValue: const Value(90), targetValue: 80,
        currentValue: const Value(90), createdAt: DateTime(2026)));
    var g = (await repo.loadAll()).single;
    expect(GoalCalc.progress(g.goal), 0);
    await repo.logProgress(g.goal, 85);
    g = (await repo.loadAll()).single;
    expect(GoalCalc.progress(g.goal), 0.5);
    expect(g.progress, hasLength(2)); // старт + запись
    await repo.logProgress(g.goal, 79.5);
    g = (await repo.loadAll()).single;
    expect(g.goal.status, 'done');
    expect(GoalCalc.progress(g.goal), 1);
    await repo.addMilestone(id, 'Минус 5 кг');
    await repo.toggleMilestone((await repo.loadAll()).single.milestones.single);
    expect((await repo.loadAll()).single.milestones.single.done, isTrue);
    expect(GoalCalc.expectedProgress(g.goal, DateTime(2026, 7, 2)), closeTo(0.5, 0.01));
  });

  test('задачи: фильтры сегодня/завтра/неделя/просроченные/выполненные', () async {
    final repo = TasksRepository(db);
    final today = Dates.today();
    await repo.addTask(title: 'Сегодня', dueDate: today, priority: 3);
    await repo.addTask(title: 'Завтра', dueDate: today.add(const Duration(days: 1)));
    await repo.addTask(title: 'Через 5 дней', dueDate: today.add(const Duration(days: 5)));
    await repo.addTask(title: 'Вчера', dueDate: today.subtract(const Duration(days: 1)));
    final doneId = await repo.addTask(title: 'Готово', dueDate: today);
    final all0 = await repo.all();
    await repo.setDone(all0.firstWhere((t) => t.id == doneId), true);
    final all = await repo.all();
    List<String> f(TaskFilter x) => TaskCalc.filter(all, x, today).map((t) => t.title).toList();
    expect(f(TaskFilter.today), ['Сегодня']);
    expect(f(TaskFilter.tomorrow), ['Завтра']);
    expect(f(TaskFilter.week), containsAll(['Сегодня', 'Завтра', 'Через 5 дней']));
    expect(f(TaskFilter.overdue), ['Вчера']);
    expect(f(TaskFilter.done), ['Готово']);
    expect(TasksRepository.doneOnTime(all.firstWhere((t) => t.id == doneId)), isTrue);
  });

  test('календарь: события из модулей без дубликатов', () async {
    final fin = FinanceRepository(db);
    await fin.addInstallment(InstallmentsCompanion.insert(
        name: 'TV', totalPrice: 300, months: 3, monthlyPayment: 100,
        firstPaymentDate: DateTime(2026, 1, 10), createdAt: DateTime(2026)));
    final i = (await fin.loadSnapshot()).installments.single.installment.id;
    await fin.payInstallment(installmentId: i, amount: 100, date: DateTime(2026, 1, 10));
    await fin.addLoan(LoansCompanion.insert(
        name: 'Кредит', principal: 1000, startBalance: 1000, monthlyPayment: 600,
        startDate: DateTime(2026), nextPaymentDate: Value(DateTime(2026, 1, 15)), createdAt: DateTime(2026)));
    final fit = FitnessRepository(db);
    final w = await fit.startWorkout(at: DateTime(2026, 1, 20, 18));
    await fit.finishWorkout(w);
    await TasksRepository(db).addTask(title: 'Сдать отчёт', dueDate: DateTime(2026, 1, 20));

    List<CalendarEvent> build() => CalendarBuilder.build(
        from: DateTime(2026, 1, 1), to: DateTime(2026, 2, 1), today: DateTime(2026, 1, 1),
        finance: financeSnap!, fitness: fitnessSnap!, tasks: tasks!);
    financeSnap = await fin.loadSnapshot();
    fitnessSnap = await fit.loadSnapshot();
    tasks = await TasksRepository(db).all();
    final events = build();
    final uids = events.map((e) => e.uid).toList();
    expect(uids.toSet().length, uids.length);
    final inst = events.where((e) => e.type == CalendarEventType.installmentPayment).toList();
    expect(inst, hasLength(1)); // только январская дата, и она оплачена
    expect(inst.single.done, isTrue);
    expect(events.where((e) => e.type == CalendarEventType.loanPayment).single.date, DateTime(2026, 1, 15));
    expect(events.where((e) => e.type == CalendarEventType.workout).single.date, DateTime(2026, 1, 20));
    expect(events.where((e) => e.type == CalendarEventType.task).single.title, 'Сдать отчёт');
    // Повторное построение даёт тот же набор (данные не копируются).
    expect(build().length, events.length);
  });
}

FinanceSnapshot? financeSnap;
FitnessSnapshot? fitnessSnap;
List<Task>? tasks;
