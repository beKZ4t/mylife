import 'package:drift/drift.dart';

// ============================================================================
// Соглашения:
//  * деньги — INTEGER в минимальных единицах валюты (тиын), никогда REAL;
//  * ставки и проценты — INTEGER в базисных пунктах (1% = 100);
//  * вес тела — граммы, объёмы — миллиметры, вес снаряда — граммы;
//  * количество акций — INTEGER × 10 000 (поддержка дробных лотов);
//  * даты — DateTime (drift хранит как unix-секунды).
// ============================================================================

// ---------------------------------- FINANCE ---------------------------------

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get bank => text().nullable()();

  /// cash | card | bank | savings | other
  TextColumn get type => text()();
  TextColumn get currency => text().withDefault(const Constant('KZT'))();

  /// Начальный баланс учитывается отдельно от доходов/расходов.
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('AccountTransfer')
class AccountTransfers extends Table {
  IntColumn get id => integer().autoIncrement()();
  @ReferenceName('outgoingTransfers')
  IntColumn get fromAccountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('incomingTransfers')
  IntColumn get toAccountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.cascade)();

  /// Сумма списания (в валюте счёта-источника).
  IntColumn get amount => integer()();

  /// Сумма зачисления (в валюте счёта-получателя; равна amount для одной валюты).
  IntColumn get amountTo => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get comment => text().nullable()();
}

@DataClassName('FinCategory')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// income | expense
  TextColumn get type => text()();
  TextColumn get icon => text().withDefault(const Constant('circle'))();

  /// Системный ключ для встроенных категорий (loans, installments, ...).
  TextColumn get systemKey => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('MoneyTransaction')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// income | expense
  TextColumn get type => text()();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  IntColumn get accountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  TextColumn get comment => text().nullable()();

  /// Если операция создана из другого модуля (платёж по кредиту/рассрочке),
  /// здесь тип источника. Такие операции редактируются только в источнике.
  TextColumn get linkedKind => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();

  /// Месяц в формате yyyymm; 0 — бюджет по умолчанию на каждый месяц.
  IntColumn get month => integer()();
  IntColumn get limitAmount => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {categoryId, month}
      ];
}

class Deposits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get bank => text().nullable()();
  TextColumn get currency => text().withDefault(const Constant('KZT'))();

  /// Сумма при открытии.
  IntColumn get initialAmount => integer().withDefault(const Constant(0))();
  IntColumn get rateBps => integer().withDefault(const Constant(0))();
  DateTimeColumn get openDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get capitalization => boolean().withDefault(const Constant(true))();

  /// Плановое ежемесячное пополнение (для прогноза и календаря).
  IntColumn get monthlyTopUp => integer().withDefault(const Constant(0))();
  IntColumn get topUpDay => integer().nullable()();

  /// Отбасы банк: расширенная карточка.
  BoolColumn get isOtbasy => boolean().withDefault(const Constant(false))();
  IntColumn get goalAmount => integer().nullable()();
  TextColumn get goalTitle => text().nullable()();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('DepositOperation')
class DepositOperations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get depositId =>
      integer().references(Deposits, #id, onDelete: KeyAction.cascade)();

  /// topup | withdrawal
  TextColumn get type => text()();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  DateTimeColumn get date => dateTime()();

  /// Счёт-источник/получатель. Перевод между своими средствами — не расход.
  IntColumn get accountId => integer()
      .nullable()
      .references(Accounts, #id, onDelete: KeyAction.setNull)();
  TextColumn get comment => text().nullable()();
}

@DataClassName('DepositInterest')
class DepositInterestHistory extends Table {
  @override
  String get tableName => 'deposit_interest_history';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get depositId =>
      integer().references(Deposits, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();

  /// true — капитализировано (увеличивает депозит), false — выплачено.
  BoolColumn get capitalized => boolean().withDefault(const Constant(true))();
  IntColumn get payoutAccountId => integer()
      .nullable()
      .references(Accounts, #id, onDelete: KeyAction.setNull)();
  TextColumn get comment => text().nullable()();
}

/// Государственная премия (Отбасы банк). Условия не зашиты в код:
/// процент и лимит пользователь вводит на каждый год.
@DataClassName('GovernmentBonus')
class GovernmentBonusHistory extends Table {
  @override
  String get tableName => 'government_bonus_history';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get depositId =>
      integer().references(Deposits, #id, onDelete: KeyAction.cascade)();
  IntColumn get year => integer()();
  IntColumn get percentBps => integer()();

  /// Годовой лимит взносов, на которые начисляется премия.
  IntColumn get annualLimit => integer()();

  /// Предварительный расчёт (не является полученными деньгами).
  IntColumn get calculatedAmount => integer().withDefault(const Constant(0))();

  /// Фактически начисленная сумма. NULL — ещё не начислено.
  IntColumn get actualAmount => integer().nullable()();
  DateTimeColumn get accruedDate => dateTime().nullable()();
  TextColumn get comment => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {depositId, year}
      ];
}

@DataClassName('InvestmentPosition')
class InvestmentPositions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get company => text()();
  TextColumn get ticker => text()();
  TextColumn get exchange => text().nullable()();
  TextColumn get currency => text().withDefault(const Constant('KZT'))();

  /// Текущая цена вводится вручную. NULL — цена не указана.
  IntColumn get currentPrice => integer().nullable()();
  DateTimeColumn get priceUpdatedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('InvestmentTransaction')
class InvestmentTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get positionId => integer()
      .references(InvestmentPositions, #id, onDelete: KeyAction.cascade)();

  /// buy | sell
  TextColumn get type => text()();

  /// Количество × 10 000.
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();

  /// Цена за 1 бумагу в минимальных единицах.
  IntColumn get price => integer()();
  IntColumn get fee => integer().withDefault(const Constant(0))();
  DateTimeColumn get date => dateTime()();
  IntColumn get accountId => integer()
      .nullable()
      .references(Accounts, #id, onDelete: KeyAction.setNull)();
  TextColumn get comment => text().nullable()();
}

class Dividends extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get positionId => integer()
      .references(InvestmentPositions, #id, onDelete: KeyAction.cascade)();

  /// Сумма после налога.
  IntColumn get amount => integer()();
  IntColumn get tax => integer().withDefault(const Constant(0))();
  DateTimeColumn get date => dateTime()();
  IntColumn get accountId => integer()
      .nullable()
      .references(Accounts, #id, onDelete: KeyAction.setNull)();
  TextColumn get comment => text().nullable()();
}

class Loans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get bank => text().nullable()();
  TextColumn get currency => text().withDefault(const Constant('KZT'))();
  IntColumn get principal => integer()();

  /// Остаток долга на дату начала учёта (если кредит взят раньше).
  IntColumn get startBalance => integer()();
  IntColumn get rateBps => integer().withDefault(const Constant(0))();
  IntColumn get monthlyPayment => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  DateTimeColumn get nextPaymentDate => dateTime().nullable()();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('LoanPayment')
class LoanPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId =>
      integer().references(Loans, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  IntColumn get amount => integer()();
  IntColumn get principalPart => integer()();
  IntColumn get interestPart => integer()();

  /// regular | partial | early
  TextColumn get kind => text()();
  IntColumn get transactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();
  TextColumn get comment => text().nullable()();
}

class Installments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get store => text().nullable()();
  TextColumn get bank => text().nullable()();
  IntColumn get totalPrice => integer()();
  IntColumn get downPayment => integer().withDefault(const Constant(0))();
  IntColumn get months => integer()();
  IntColumn get monthlyPayment => integer()();
  DateTimeColumn get firstPaymentDate => dateTime()();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('InstallmentPayment')
class InstallmentPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get installmentId =>
      integer().references(Installments, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  IntColumn get amount => integer()();

  /// regular | early
  TextColumn get kind => text().withDefault(const Constant('regular'))();
  IntColumn get transactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();
}

@DataClassName('PersonalDebt')
class PersonalDebts extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// i_owe — я должен; owes_me — мне должны.
  TextColumn get direction => text()();
  TextColumn get personName => text()();
  TextColumn get currency => text().withDefault(const Constant('KZT'))();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get comment => text().nullable()();

  /// Счёт, через который прошли деньги при возникновении долга (необязательно).
  IntColumn get accountId => integer()
      .nullable()
      .references(Accounts, #id, onDelete: KeyAction.setNull)();
  BoolColumn get forgiven => boolean().withDefault(const Constant(false))();
}

@DataClassName('PersonalDebtPayment')
class PersonalDebtPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get debtId =>
      integer().references(PersonalDebts, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  DateTimeColumn get date => dateTime()();
  IntColumn get accountId => integer()
      .nullable()
      .references(Accounts, #id, onDelete: KeyAction.setNull)();
  TextColumn get comment => text().nullable()();
}

/// Ежемесячные снимки чистого капитала (история).
@DataClassName('NetWorthSnapshot')
class NetWorthSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// yyyymm
  IntColumn get month => integer().unique()();
  IntColumn get assets => integer()();
  IntColumn get liabilities => integer()();
  IntColumn get netWorth => integer()();
  DateTimeColumn get updatedAt => dateTime()();
}

// ---------------------------------- FITNESS ---------------------------------

@DataClassName('BodyMeasurement')
class BodyMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();

  /// Граммы.
  IntColumn get weight => integer().nullable()();

  /// Все объёмы — миллиметры.
  IntColumn get chest => integer().nullable()();
  IntColumn get waist => integer().nullable()();
  IntColumn get belly => integer().nullable()();
  IntColumn get shoulders => integer().nullable()();
  IntColumn get armRight => integer().nullable()();
  IntColumn get armLeft => integer().nullable()();
  IntColumn get forearm => integer().nullable()();
  IntColumn get hips => integer().nullable()();
  IntColumn get legRight => integer().nullable()();
  IntColumn get legLeft => integer().nullable()();
  IntColumn get calves => integer().nullable()();

  // v3: зоны 3D-модели. [forearm] и [calves] остались от v2 (один замер на обе
  // стороны) и читаются, только если левое/правое значение не задано.
  IntColumn get neck => integer().nullable()();
  IntColumn get lowerBelly => integer().nullable()();
  IntColumn get forearmLeft => integer().nullable()();
  IntColumn get forearmRight => integer().nullable()();
  IntColumn get calfLeft => integer().nullable()();
  IntColumn get calfRight => integer().nullable()();
  IntColumn get back => integer().nullable()();
  IntColumn get backWidth => integer().nullable()();
  IntColumn get triceps => integer().nullable()();
  IntColumn get glutes => integer().nullable()();
  IntColumn get hamstring => integer().nullable()();
  TextColumn get comment => text().nullable()();
}

@DataClassName('ProgressPhoto')
class ProgressPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get measurementId => integer()
      .nullable()
      .references(BodyMeasurements, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();

  /// Имя файла в каталоге документов приложения.
  TextColumn get fileName => text()();
}

@DataClassName('ExerciseDef')
class ExerciseLibrary extends Table {
  @override
  String get tableName => 'exercise_library';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();

  /// strength | bodyweight | pullup
  TextColumn get kind => text().withDefault(const Constant('strength'))();
  TextColumn get muscleGroup => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

@DataClassName('WorkoutSession')
class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();

  /// strength | cardio | functional | stretching | other
  TextColumn get type => text().withDefault(const Constant('strength'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  /// Продолжительность в секундах (заполняется при завершении или вручную).
  IntColumn get durationSec => integer().nullable()();
  TextColumn get comment => text().nullable()();
}

@DataClassName('WorkoutExercise')
class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId =>
      integer().references(ExerciseLibrary, #id, onDelete: KeyAction.restrict)();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();

  /// Собственный вес (граммы) — для подтягиваний.
  IntColumn get bodyWeight => integer().nullable()();
  TextColumn get comment => text().nullable()();
}

@DataClassName('WorkoutSet')
class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutExerciseId => integer()
      .references(WorkoutExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();

  /// Вес снаряда / дополнительный вес, граммы.
  IntColumn get weight => integer().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get restSec => integer().nullable()();

  /// Резинка-помощник (подтягивания): null — без резинки.
  TextColumn get band => text().nullable()();
  TextColumn get comment => text().nullable()();
}

/// Личные рекорды. Пересчитываются из подходов при завершении тренировки.
@DataClassName('ExerciseRecord')
class ExerciseRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exerciseId =>
      integer().references(ExerciseLibrary, #id, onDelete: KeyAction.cascade)();

  /// max_weight | max_reps | max_volume_set | max_session_reps
  TextColumn get recordType => text()();
  IntColumn get value => integer()();
  IntColumn get sessionId => integer()
      .nullable()
      .references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get achievedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {exerciseId, recordType}
      ];
}

// ----------------------------------- OTHER ----------------------------------

class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get icon => text().withDefault(const Constant('check'))();

  /// daily | weekly
  TextColumn get scheduleType => text().withDefault(const Constant('daily'))();

  /// Битовая маска дней недели (Пн = 1, Вт = 2, ... Вс = 64).
  IntColumn get weekdays => integer().withDefault(const Constant(127))();

  /// Время напоминания в минутах от полуночи, null — без напоминания.
  IntColumn get reminderMinutes => integer().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('HabitCompletion')
class HabitCompletions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId =>
      integer().references(Habits, #id, onDelete: KeyAction.cascade)();

  /// yyyymmdd
  IntColumn get dayKey => integer()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {habitId, dayKey}
      ];
}

class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();

  /// finance | health | career | education | growth
  TextColumn get category => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get deadline => dateTime().nullable()();
  RealColumn get startValue => real().withDefault(const Constant(0))();
  RealColumn get targetValue => real()();
  RealColumn get currentValue => real().withDefault(const Constant(0))();
  TextColumn get unit => text().nullable()();

  /// active | done | archived
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('GoalProgressEntry')
class GoalProgress extends Table {
  @override
  String get tableName => 'goal_progress';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId =>
      integer().references(Goals, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  RealColumn get value => real()();
  TextColumn get note => text().nullable()();
}

@DataClassName('GoalMilestone')
class GoalMilestones extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId =>
      integer().references(Goals, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
}

class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// 0 — нет, 1 — низкий, 2 — средний, 3 — высокий.
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get category => text().nullable()();

  /// todo | in_progress | done
  TextColumn get status => text().withDefault(const Constant('todo'))();
  DateTimeColumn get reminderAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get goalId => integer()
      .nullable()
      .references(Goals, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('LifeScoreEntry')
class LifeScoreHistory extends Table {
  @override
  String get tableName => 'life_score_history';

  IntColumn get id => integer().autoIncrement()();

  /// yyyymmdd — одна запись в день.
  IntColumn get dayKey => integer().unique()();
  IntColumn get total => integer()();
  IntColumn get finance => integer().nullable()();
  IntColumn get fitness => integer().nullable()();
  IntColumn get habits => integer().nullable()();
  IntColumn get goalsTasks => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Двоичные данные, которые на iOS лежат файлами, а в веб-версии хранятся
/// в базе: фото прогресса (kind = 'photo') и локальные резервные копии
/// (kind = 'backup'). В JSON-бэкап не входит.
@DataClassName('LocalBlob')
class LocalBlobs extends Table {
  @override
  String get tableName => 'local_blobs';

  TextColumn get name => text()();
  TextColumn get kind => text()();
  BlobColumn get data => blob()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {name};
}
