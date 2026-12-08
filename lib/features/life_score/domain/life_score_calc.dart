/// Веса направлений (в процентах, сумма может быть любой — нормируется).
class LifeScoreWeights {
  const LifeScoreWeights({
    this.finance = 20,
    this.fitness = 30,
    this.habits = 30,
    this.goalsTasks = 20,
  });
  final int finance;
  final int fitness;
  final int habits;
  final int goalsTasks;

  static const defaults = LifeScoreWeights();

  Map<String, int> toMap() => {
        'finance': finance,
        'fitness': fitness,
        'habits': habits,
        'goalsTasks': goalsTasks,
      };

  factory LifeScoreWeights.fromMap(Map<String, dynamic> m) => LifeScoreWeights(
        finance: (m['finance'] as num?)?.toInt() ?? 20,
        fitness: (m['fitness'] as num?)?.toInt() ?? 30,
        habits: (m['habits'] as num?)?.toInt() ?? 30,
        goalsTasks: (m['goalsTasks'] as num?)?.toInt() ?? 20,
      );
}

/// Входные метрики. Все поля nullable: null — «данных нет», а не ноль.
/// Ни одна метрика не зависит от размера зарплаты, веса тела или суммы
/// накоплений — только от поведения и дисциплины.
class LifeScoreInput {
  const LifeScoreInput({
    this.savingsRate,
    this.budgetsTotal = 0,
    this.budgetsKept = 0,
    this.scheduledPayments = 0,
    this.overduePayments = 0,
    this.workoutsLast7,
    this.workoutTarget = 3,
    this.daysSinceMeasurement,
    this.habitsScheduled7 = 0,
    this.habitsDone7 = 0,
    this.tasksDueLast7 = 0,
    this.tasksDoneOnTimeLast7 = 0,
    this.tasksOverdueNow = 0,
    this.goalsOnTrack = const [],
  });

  // Finance
  /// Норма сбережений за текущий месяц (cash flow / income); null — нет доходов.
  final double? savingsRate;
  final int budgetsTotal;
  final int budgetsKept;

  /// Активные обязательства с платежами (кредиты, рассрочки, долги со сроком).
  final int scheduledPayments;
  final int overduePayments;

  // Fitness
  /// null — пользователь ещё не вёл тренировки.
  final int? workoutsLast7;
  final int workoutTarget;

  /// null — замеров не было.
  final int? daysSinceMeasurement;

  // Habits
  final int habitsScheduled7;
  final int habitsDone7;

  // Goals & tasks
  final int tasksDueLast7;
  final int tasksDoneOnTimeLast7;
  final int tasksOverdueNow;

  /// Для каждой цели с дедлайном — отношение прогресса к ожидаемому (0..1).
  final List<double> goalsOnTrack;
}

class ScoreFactor {
  const ScoreFactor(this.label, this.score, this.detail);
  final String label;
  final int score;
  final String detail;
}

class ComponentScore {
  const ComponentScore(this.key, this.title, this.score, this.factors);
  final String key;
  final String title;

  /// null — направление неприменимо (нет данных), вес перераспределяется.
  final int? score;
  final List<ScoreFactor> factors;
}

class LifeScoreResult {
  const LifeScoreResult(this.total, this.components, this.effectiveWeights);

  /// null — данных недостаточно ни по одному направлению.
  final int? total;
  final List<ComponentScore> components;

  /// Фактические веса после перенормировки (сумма = 1).
  final Map<String, double> effectiveWeights;

  ComponentScore component(String key) =>
      components.firstWhere((c) => c.key == key);
}

class LifeScoreCalc {
  LifeScoreCalc._();

  static int _clamp(double v) => v.isNaN ? 0 : v.clamp(0, 100).round();

  static int? _avg(List<ScoreFactor> f) {
    if (f.isEmpty) return null;
    return (f.map((e) => e.score).reduce((a, b) => a + b) / f.length).round();
  }

  static ComponentScore finance(LifeScoreInput i) {
    final f = <ScoreFactor>[];
    if (i.savingsRate != null) {
      // 20% сбережений и выше = 100; отрицательный поток = 0.
      final s = _clamp(i.savingsRate! / 0.20 * 100);
      f.add(ScoreFactor('Норма сбережений', s,
          '${(i.savingsRate! * 100).round()}% дохода сохранено в этом месяце'));
    }
    if (i.budgetsTotal > 0) {
      f.add(ScoreFactor('Бюджеты', _clamp(i.budgetsKept / i.budgetsTotal * 100),
          '${i.budgetsKept} из ${i.budgetsTotal} бюджетов не превышены'));
    }
    if (i.scheduledPayments > 0) {
      final s = _clamp(100 - i.overduePayments / i.scheduledPayments * 100);
      f.add(ScoreFactor('Платежи вовремя', s,
          i.overduePayments == 0
              ? 'Просрочек нет'
              : 'Просрочено: ${i.overduePayments}'));
    }
    return ComponentScore('finance', 'Финансы', _avg(f), f);
  }

  static ComponentScore fitness(LifeScoreInput i) {
    final f = <ScoreFactor>[];
    if (i.workoutsLast7 != null) {
      final target = i.workoutTarget <= 0 ? 1 : i.workoutTarget;
      f.add(ScoreFactor(
          'Тренировки за 7 дней',
          _clamp(i.workoutsLast7! / target * 100),
          '${i.workoutsLast7} из $target запланированных'));
    }
    if (i.daysSinceMeasurement != null) {
      final d = i.daysSinceMeasurement!;
      // ≤ 7 дней = 100, линейно до 0 к 28 дням.
      final s = d <= 7 ? 100 : _clamp(100 - (d - 7) / 21 * 100);
      f.add(ScoreFactor('Регулярность замеров', s,
          d == 0 ? 'Замер сегодня' : 'Последний замер $d дн. назад'));
    }
    return ComponentScore('fitness', 'Фитнес', _avg(f), f);
  }

  static ComponentScore habits(LifeScoreInput i) {
    final f = <ScoreFactor>[];
    if (i.habitsScheduled7 > 0) {
      f.add(ScoreFactor(
          'Выполнение привычек за 7 дней',
          _clamp(i.habitsDone7 / i.habitsScheduled7 * 100),
          '${i.habitsDone7} из ${i.habitsScheduled7} отметок'));
    }
    return ComponentScore('habits', 'Привычки', _avg(f), f);
  }

  static ComponentScore goalsTasks(LifeScoreInput i) {
    final f = <ScoreFactor>[];
    if (i.tasksDueLast7 > 0 || i.tasksOverdueNow > 0) {
      final denom = i.tasksDueLast7 + i.tasksOverdueNow;
      f.add(ScoreFactor(
          'Задачи в срок',
          _clamp(i.tasksDoneOnTimeLast7 / (denom == 0 ? 1 : denom) * 100),
          'Вовремя: ${i.tasksDoneOnTimeLast7}, просрочено: ${i.tasksOverdueNow}'));
    }
    if (i.goalsOnTrack.isNotEmpty) {
      final avg =
          i.goalsOnTrack.reduce((a, b) => a + b) / i.goalsOnTrack.length;
      f.add(ScoreFactor('Цели по графику', _clamp(avg * 100),
          '${i.goalsOnTrack.length} целей с дедлайном'));
    }
    return ComponentScore('goalsTasks', 'Цели и задачи', _avg(f), f);
  }

  /// Life Score = Σ(score × weight) / Σ(weight) по применимым направлениям.
  /// При весах 20/30/30/20 и всех данных это ровно
  /// Finance×0.20 + Fitness×0.30 + Habits×0.30 + GoalsTasks×0.20.
  static LifeScoreResult compute(LifeScoreInput input,
      [LifeScoreWeights weights = LifeScoreWeights.defaults]) {
    final comps = [
      finance(input),
      fitness(input),
      habits(input),
      goalsTasks(input),
    ];
    final w = weights.toMap();
    var weightSum = 0;
    for (final c in comps) {
      if (c.score != null) weightSum += w[c.key]!;
    }
    if (weightSum <= 0) {
      return LifeScoreResult(null, comps, const {});
    }
    var total = 0.0;
    final eff = <String, double>{};
    for (final c in comps) {
      if (c.score == null) continue;
      final ew = w[c.key]! / weightSum;
      eff[c.key] = ew;
      total += c.score! * ew;
    }
    return LifeScoreResult(total.round().clamp(0, 100), comps, eff);
  }
}
