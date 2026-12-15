import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  // finance
  Accounts,
  AccountTransfers,
  Categories,
  Transactions,
  Budgets,
  Deposits,
  DepositOperations,
  DepositInterestHistory,
  GovernmentBonusHistory,
  InvestmentPositions,
  InvestmentTransactions,
  Dividends,
  Loans,
  LoanPayments,
  Installments,
  InstallmentPayments,
  PersonalDebts,
  PersonalDebtPayments,
  NetWorthSnapshots,
  // fitness
  BodyMeasurements,
  ProgressPhotos,
  ExerciseLibrary,
  WorkoutSessions,
  WorkoutExercises,
  WorkoutSets,
  ExerciseRecords,
  // other
  Habits,
  HabitCompletions,
  Goals,
  GoalProgress,
  GoalMilestones,
  Tasks,
  LifeScoreHistory,
  AppSettings,
  LocalBlobs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ??
            driftDatabase(
              name: 'mylife',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ));

  /// Текущая версия схемы. При изменении схемы — увеличить и добавить шаг
  /// в [migration].onUpgrade.
  static const currentSchemaVersion = 3;

  @override
  int get schemaVersion => currentSchemaVersion;

  /// Порядок таблиц, безопасный для вставки (родители раньше детей).
  /// Используется в резервном копировании. [localBlobs] сюда намеренно
  /// не входит: это файлы (фото, локальные копии), а не данные для JSON.
  List<TableInfo<Table, dynamic>> get tablesInInsertOrder => [
        appSettings,
        accounts,
        categories,
        accountTransfers,
        transactions,
        budgets,
        deposits,
        depositOperations,
        depositInterestHistory,
        governmentBonusHistory,
        investmentPositions,
        investmentTransactions,
        dividends,
        loans,
        loanPayments,
        installments,
        installmentPayments,
        personalDebts,
        personalDebtPayments,
        netWorthSnapshots,
        bodyMeasurements,
        progressPhotos,
        exerciseLibrary,
        workoutSessions,
        workoutExercises,
        workoutSets,
        exerciseRecords,
        habits,
        habitCompletions,
        goals,
        goalProgress,
        goalMilestones,
        tasks,
        lifeScoreHistory,
      ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
          await seedReferenceData();
        },
        onUpgrade: (m, from, to) async {
          // v2: таблица local_blobs (фото и копии в веб-версии).
          if (from < 2) await m.createTable(localBlobs);
          // v3: зоны 3D-модели тела. Уже добавленные колонки пропускаются,
          // чтобы прерванное обновление можно было повторить.
          if (from < 3) {
            final t = bodyMeasurements;
            final info = await customSelect('PRAGMA table_info(body_measurements)').get();
            final have = {for (final r in info) r.read<String>('name')};
            for (final c in [
              t.neck,
              t.lowerBelly,
              t.forearmLeft,
              t.forearmRight,
              t.calfLeft,
              t.calfRight,
              t.back,
              t.backWidth,
              t.triceps,
              t.glutes,
              t.hamstring,
            ]) {
              if (!have.contains(c.name)) await m.addColumn(t, c);
            }
          }
          await _createIndexes();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    const statements = [
      'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date)',
      'CREATE INDEX IF NOT EXISTS idx_tx_account ON transactions(account_id)',
      'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id)',
      'CREATE INDEX IF NOT EXISTS idx_transfer_from ON account_transfers(from_account_id)',
      'CREATE INDEX IF NOT EXISTS idx_transfer_to ON account_transfers(to_account_id)',
      'CREATE INDEX IF NOT EXISTS idx_depop_deposit ON deposit_operations(deposit_id)',
      'CREATE INDEX IF NOT EXISTS idx_depint_deposit ON deposit_interest_history(deposit_id)',
      'CREATE INDEX IF NOT EXISTS idx_invtx_position ON investment_transactions(position_id)',
      'CREATE INDEX IF NOT EXISTS idx_div_position ON dividends(position_id)',
      'CREATE INDEX IF NOT EXISTS idx_loanpay_loan ON loan_payments(loan_id)',
      'CREATE INDEX IF NOT EXISTS idx_instpay_inst ON installment_payments(installment_id)',
      'CREATE INDEX IF NOT EXISTS idx_debtpay_debt ON personal_debt_payments(debt_id)',
      'CREATE INDEX IF NOT EXISTS idx_measure_date ON body_measurements(date)',
      'CREATE INDEX IF NOT EXISTS idx_session_started ON workout_sessions(started_at)',
      'CREATE INDEX IF NOT EXISTS idx_wex_session ON workout_exercises(session_id)',
      'CREATE INDEX IF NOT EXISTS idx_wex_exercise ON workout_exercises(exercise_id)',
      'CREATE INDEX IF NOT EXISTS idx_wset_wex ON workout_sets(workout_exercise_id)',
      'CREATE INDEX IF NOT EXISTS idx_habitc_day ON habit_completions(day_key)',
      'CREATE INDEX IF NOT EXISTS idx_goalprog_goal ON goal_progress(goal_id)',
      'CREATE INDEX IF NOT EXISTS idx_tasks_due ON tasks(due_date)',
    ];
    for (final s in statements) {
      await customStatement(s);
    }
  }

  /// Справочники: категории и библиотека упражнений. Это не пользовательские
  /// данные и не «тестовые записи» — без них нельзя создать операцию.
  Future<void> seedReferenceData() async {
    const income = [
      ('Зарплата', 'salary', null),
      ('Подработка', 'work', null),
      ('Премия', 'bonus', null),
      ('Подарки', 'gift', null),
      ('Другие доходы', 'other', null),
    ];
    const expense = [
      ('Продукты', 'grocery', null),
      ('Топливо', 'fuel', null),
      ('Такси', 'taxi', null),
      ('Обед', 'lunch', null),
      ('Покупки', 'shopping', null),
      ('Развлечения', 'fun', null),
      ('Коммунальные услуги', 'utilities', null),
      ('Кредиты', 'loan', 'loans'),
      ('Рассрочки', 'installment', 'installments'),
      ('Здоровье', 'health', null),
      ('Другие расходы', 'other', null),
    ];
    await batch((b) {
      for (final c in income) {
        b.insert(
            categories,
            CategoriesCompanion.insert(
                name: c.$1, type: 'income', icon: Value(c.$2), systemKey: Value(c.$3)));
      }
      for (final c in expense) {
        b.insert(
            categories,
            CategoriesCompanion.insert(
                name: c.$1, type: 'expense', icon: Value(c.$2), systemKey: Value(c.$3)));
      }
      const exercises = [
        ('Жим лёжа', 'strength', 'Грудь'),
        ('Приседания', 'strength', 'Ноги'),
        ('Становая тяга', 'strength', 'Спина'),
        ('Подтягивания', 'pullup', 'Спина'),
        ('Отжимания', 'bodyweight', 'Грудь'),
        ('Жим гантелей', 'strength', 'Грудь'),
        ('Бицепс', 'strength', 'Руки'),
        ('Трицепс', 'strength', 'Руки'),
        ('Тяга верхнего блока', 'strength', 'Спина'),
      ];
      for (final e in exercises) {
        b.insert(
            exerciseLibrary,
            ExerciseLibraryCompanion.insert(
                name: e.$1,
                kind: Value(e.$2),
                muscleGroup: Value(e.$3),
                isDefault: const Value(true)));
      }
    });
  }

  /// Проверка целостности SQLite и внешних ключей.
  /// Возвращает список проблем (пустой — всё в порядке).
  Future<List<String>> checkIntegrity() async {
    final problems = <String>[];
    final integrity = await customSelect('PRAGMA integrity_check').get();
    for (final row in integrity) {
      final v = row.data.values.first?.toString() ?? '';
      if (v != 'ok') problems.add('integrity: $v');
    }
    final fk = await customSelect('PRAGMA foreign_key_check').get();
    for (final row in fk) {
      problems.add('foreign key: ${row.data}');
    }
    return problems;
  }

  /// Полная очистка пользовательских данных с восстановлением справочников.
  Future<void> wipeAllData() async {
    await transaction(() async {
      for (final t in tablesInInsertOrder.reversed) {
        await customStatement('DELETE FROM "${t.actualTableName}"');
      }
      // Фото удаляются вместе с данными; локальные копии остаются.
      await customStatement("DELETE FROM local_blobs WHERE kind = 'photo'");
      await customStatement("DELETE FROM sqlite_sequence");
      await customStatement('PRAGMA foreign_keys = ON');
      await seedReferenceData();
    });
  }
}
