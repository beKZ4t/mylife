import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';

class GoalCalc {
  GoalCalc._();

  static const categories = {
    'finance': 'Финансы',
    'health': 'Здоровье',
    'career': 'Карьера',
    'education': 'Образование',
    'growth': 'Личное развитие',
  };

  /// Прогресс 0..1: (текущее − начальное) / (цель − начальное).
  /// Работает и для убывающих целей (например, снизить вес).
  static double progress(Goal g) {
    if (g.status == 'done') return 1;
    final span = g.targetValue - g.startValue;
    if (span == 0) return g.currentValue == g.targetValue ? 1 : 0;
    final p = (g.currentValue - g.startValue) / span;
    return p.clamp(0.0, 1.0);
  }

  /// Ожидаемый прогресс по времени (0..1); null — нет дедлайна.
  static double? expectedProgress(Goal g, DateTime today) {
    if (g.deadline == null) return null;
    final total = Dates.daysBetween(g.startDate, g.deadline!);
    if (total <= 0) return 1;
    final passed = Dates.daysBetween(g.startDate, today);
    return (passed / total).clamp(0.0, 1.0);
  }

  /// Идёт ли цель по графику: прогресс ≥ ожидаемого.
  static double? onTrackRatio(Goal g, DateTime today) {
    final exp = expectedProgress(g, today);
    if (exp == null || exp == 0) return null;
    return (progress(g) / exp).clamp(0.0, 1.0);
  }

  static double overallProgress(Iterable<Goal> goals) {
    final active = goals.where((g) => g.status != 'archived').toList();
    if (active.isEmpty) return 0;
    return active.map(progress).reduce((a, b) => a + b) / active.length;
  }
}
