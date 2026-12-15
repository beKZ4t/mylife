import '../../../data/database/app_database.dart';

/// Описание показателя тела: ключ, подпись и извлечение значения.
class MeasureField {
  const MeasureField(this.key, this.label, this.unit, this.read);
  final String key;
  final String label;

  /// kg | cm
  final String unit;
  final int? Function(BodyMeasurement m) read;

  static final all = <MeasureField>[
    MeasureField('weight', 'Вес', 'кг', (m) => m.weight),
    MeasureField('neck', 'Шея', 'см', (m) => m.neck),
    MeasureField('shoulders', 'Плечи', 'см', (m) => m.shoulders),
    MeasureField('chest', 'Грудь', 'см', (m) => m.chest),
    MeasureField('waist', 'Талия', 'см', (m) => m.waist),
    MeasureField('belly', 'Живот', 'см', (m) => m.belly),
    MeasureField('lowerBelly', 'Низ живота', 'см', (m) => m.lowerBelly),
    MeasureField('hips', 'Бёдра', 'см', (m) => m.hips),
    MeasureField('armLeft', 'Левый бицепс', 'см', (m) => m.armLeft),
    MeasureField('armRight', 'Правый бицепс', 'см', (m) => m.armRight),
    MeasureField('forearmLeft', 'Левое предплечье', 'см', (m) => m.forearmLeft ?? m.forearm),
    MeasureField('forearmRight', 'Правое предплечье', 'см', (m) => m.forearmRight ?? m.forearm),
    MeasureField('legLeft', 'Левое бедро', 'см', (m) => m.legLeft),
    MeasureField('legRight', 'Правое бедро', 'см', (m) => m.legRight),
    MeasureField('calfLeft', 'Левая икра', 'см', (m) => m.calfLeft ?? m.calves),
    MeasureField('calfRight', 'Правая икра', 'см', (m) => m.calfRight ?? m.calves),
    MeasureField('back', 'Спина', 'см', (m) => m.back),
    MeasureField('backWidth', 'Ширина спины', 'см', (m) => m.backWidth),
    MeasureField('triceps', 'Трицепс', 'см', (m) => m.triceps),
    MeasureField('glutes', 'Ягодицы', 'см', (m) => m.glutes),
    MeasureField('hamstring', 'Задняя поверхность бедра', 'см', (m) => m.hamstring),
  ];

  static MeasureField byKey(String key) => all.firstWhere((f) => f.key == key);

  /// Делитель хранимого значения: граммы → кг, миллиметры → см.
  int get scale => unit == 'кг' ? 1000 : 10;

  String withUnit(int v) => '${format(v)} $unit';
  String signed(int v) => '${v > 0 ? '+' : ''}${withUnit(v)}';

  /// Вес хранится в граммах, объёмы — в мм. Форматирование с одним знаком.
  String format(int v) => Units.format(v, scale);
}

class Units {
  Units._();

  /// 82450 г -> «82,5»; 1015 мм -> «101,5».
  static String format(int v, int scale) {
    final neg = v < 0;
    final a = v.abs();
    final whole = a ~/ scale;
    final tenths = ((a % scale) * 10 + scale ~/ 2) ~/ scale;
    final w = tenths == 10 ? whole + 1 : whole;
    final t = tenths == 10 ? 0 : tenths;
    final s = t == 0 ? '$w' : '$w,$t';
    return neg ? '−$s' : s;
  }

  /// «82,5» -> 82500 (scale = 1000) ; «101,5» -> 1015 (scale = 10).
  static int? parse(String? input, int scale) {
    if (input == null) return null;
    final s = input.trim().replaceAll(',', '.');
    if (s.isEmpty) return null;
    if (!RegExp(r'^\d+(\.\d{0,3})?$').hasMatch(s)) return null;
    final parts = s.split('.');
    final whole = int.parse(parts[0]);
    var frac = 0;
    if (parts.length > 1 && parts[1].isNotEmpty) {
      final digits = parts[1];
      final scaleDigits = scale.toString().length - 1;
      final padded = digits.padRight(scaleDigits, '0').substring(0, scaleDigits);
      frac = int.parse(padded);
    }
    return whole * scale + frac;
  }

  static String kg(int grams) => '${format(grams, 1000)} кг';
  static String cm(int mm) => '${format(mm, 10)} см';
}

class MeasurementDelta {
  const MeasurementDelta(this.field, this.current, this.previous);
  final MeasureField field;
  final int? current;
  final int? previous;
  int? get delta =>
      current != null && previous != null ? current! - previous! : null;
}

class MeasurementCalc {
  MeasurementCalc._();

  /// Сравнение двух замеров по каждому показателю.
  static List<MeasurementDelta> compare(
      BodyMeasurement current, BodyMeasurement? previous) {
    return [
      for (final f in MeasureField.all)
        MeasurementDelta(
            f, f.read(current), previous == null ? null : f.read(previous)),
    ];
  }

  /// Последнее известное значение показателя и изменение к предыдущему
  /// известному. [sortedDesc] — замеры от новых к старым.
  static (int?, int?) latestWithChange(
      List<BodyMeasurement> sortedDesc, MeasureField f) {
    int? latest;
    for (final m in sortedDesc) {
      final v = f.read(m);
      if (v == null) continue;
      if (latest == null) {
        latest = v;
      } else {
        return (latest, latest - v);
      }
    }
    return (latest, null);
  }

  /// Замеры, где показатель заполнен, в исходном порядке.
  static List<(BodyMeasurement, int)> entries(List<BodyMeasurement> list, MeasureField f) => [
        for (final m in list)
          if (f.read(m) != null) (m, f.read(m)!)
      ];

  /// Ряд для графика: (дата, значение) по возрастанию даты.
  static List<(DateTime, int)> series(
      List<BodyMeasurement> all, MeasureField f, {DateTime? from}) {
    final list = [
      for (final m in all)
        if (f.read(m) != null && (from == null || !m.date.isBefore(from))) (m.date, f.read(m)!)
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return list;
  }
}

// ================================= WORKOUTS =================================

class SetStats {
  const SetStats(this.weight, this.reps);
  final int weight; // граммы
  final int reps;

  /// Объём подхода: вес × повторения (граммы × раз).
  int get volume => weight * reps;
}

class ExerciseSessionStats {
  const ExerciseSessionStats({
    required this.sessionId,
    required this.date,
    required this.sets,
    required this.bodyWeight,
  });
  final int sessionId;
  final DateTime date;
  final List<WorkoutSet> sets;
  final int? bodyWeight;

  int get totalReps => sets.fold(0, (a, s) => a + s.reps);
  int get volume => sets.fold(0, (a, s) => a + s.weight * s.reps);
  int get maxWeight => sets.fold(0, (a, s) => s.weight > a ? s.weight : a);
  int get maxReps => sets.fold(0, (a, s) => s.reps > a ? s.reps : a);

  /// Рабочий вес: максимальный вес, с которым сделано ≥ 1 повторение.
  int get workingWeight =>
      sets.where((s) => s.reps > 0).fold(0, (a, s) => s.weight > a ? s.weight : a);

  /// Лучший подход: по весу, затем по повторениям.
  WorkoutSet? get bestSet {
    WorkoutSet? best;
    for (final s in sets) {
      if (s.reps <= 0) continue;
      if (best == null ||
          s.weight > best.weight ||
          (s.weight == best.weight && s.reps > best.reps)) {
        best = s;
      }
    }
    return best;
  }

  /// Расчётный 1ПМ по Эпли (кг), только для отображения.
  double get estimated1Rm {
    final b = bestSet;
    if (b == null || b.weight == 0) return 0;
    return b.weight / 1000 * (1 + b.reps / 30);
  }

  // --- подтягивания ---
  bool get usedBand => sets.any((s) => s.band != null && s.band!.isNotEmpty);
  int get maxAddedWeight => maxWeight;
}

class ExerciseHistory {
  const ExerciseHistory(this.sessions);

  /// От старых к новым.
  final List<ExerciseSessionStats> sessions;

  ExerciseSessionStats? get last => sessions.isEmpty ? null : sessions.last;
  int get bestWeight =>
      sessions.fold(0, (a, s) => s.maxWeight > a ? s.maxWeight : a);
  int get bestReps => sessions.fold(0, (a, s) => s.maxReps > a ? s.maxReps : a);
  int get bestSessionReps =>
      sessions.fold(0, (a, s) => s.totalReps > a ? s.totalReps : a);
  int get totalVolume => sessions.fold(0, (a, s) => a + s.volume);

  /// Сессии за последние [days] дней от [now].
  List<ExerciseSessionStats> within(int days, DateTime now) {
    final from = now.subtract(Duration(days: days));
    return sessions.where((s) => !s.date.isBefore(from)).toList();
  }
}

class PersonalRecordCandidate {
  const PersonalRecordCandidate(this.type, this.value);

  /// max_weight | max_reps | max_volume_set | max_session_reps
  final String type;
  final int value;

  static const labels = {
    'max_weight': 'Максимальный вес',
    'max_reps': 'Максимум повторений в подходе',
    'max_volume_set': 'Объём подхода',
    'max_session_reps': 'Повторений за тренировку',
  };
}

class WorkoutCalc {
  WorkoutCalc._();

  /// Рекорды-кандидаты из одной тренировки для одного упражнения.
  static List<PersonalRecordCandidate> candidates(ExerciseSessionStats s) {
    final valid = s.sets.where((x) => x.reps > 0).toList();
    if (valid.isEmpty) return const [];
    final maxVolSet =
        valid.fold<int>(0, (a, x) => x.weight * x.reps > a ? x.weight * x.reps : a);
    return [
      if (s.maxWeight > 0) PersonalRecordCandidate('max_weight', s.maxWeight),
      PersonalRecordCandidate('max_reps', s.maxReps),
      if (maxVolSet > 0) PersonalRecordCandidate('max_volume_set', maxVolSet),
      PersonalRecordCandidate('max_session_reps', s.totalReps),
    ];
  }

  /// Новые рекорды: кандидаты, превосходящие существующие.
  static List<PersonalRecordCandidate> newRecords(
      List<PersonalRecordCandidate> candidates,
      Map<String, int> existing) {
    return [
      for (final c in candidates)
        if (c.value > (existing[c.type] ?? 0)) c
    ];
  }

  /// Количество тренировок в интервале [from, to).
  static int countInRange(
      Iterable<WorkoutSession> sessions, DateTime from, DateTime to) {
    return sessions
        .where((s) =>
            s.finishedAt != null &&
            !s.startedAt.isBefore(from) &&
            s.startedAt.isBefore(to))
        .length;
  }
}
