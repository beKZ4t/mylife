/// Веса направлений (в процентах, сумма может быть любой — нормируется).
class LifeScoreWeights {
  const LifeScoreWeights({
    this.fitness = 60,
    this.goalsTasks = 40,
  });
  final int fitness;
  final int goalsTasks;

  static const defaults = LifeScoreWeights();

  Map<String, int> toMap() => {
        'fitness': fitness,
        'goalsTasks': goalsTasks,
      };

  /// В сохранённых ранее весах могут быть ключи удалённых направлений
  /// (финансы, привычки) — они игнорируются, пропорция остальных та же.
  factory LifeScoreWeights.fromMap(Map<String, dynamic> m) {
    final w = LifeScoreWeights(
      fitness: (m['fitness'] as num?)?.toInt() ?? defaults.fitness,
      goalsTasks: (m['goalsTasks'] as num?)?.toInt() ?? defaults.goalsTasks,
    );
    return w.fitness + w.goalsTasks > 0 ? w : defaults;
  }
}

/// Входные метрики. Все поля nullable: null — «данных нет», а не ноль.
/// Ни одна метрика не зависит от веса тела — только от поведения.
class LifeScoreInput {
  const LifeScoreInput({
    this.workoutsLast7,
    this.workoutTarget = 3,
    this.daysSinceMeasurement,
    this.tasksDueLast7 = 0,
    this.tasksDoneOnTimeLast7 = 0,
    this.tasksOverdueNow = 0,
    this.goalsOnTrack = const [],
  });

  // Fitness
  /// null — пользователь ещё не вёл тренировки.
  final int? workoutsLast7;
  final int workoutTarget;

  /// null — замеров не было.
  final int? daysSinceMeasurement;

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
  static LifeScoreResult compute(LifeScoreInput input,
      [LifeScoreWeights weights = LifeScoreWeights.defaults]) {
    final comps = [
      fitness(input),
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
