import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../data/database/app_database.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/life_score_calc.dart';
import '../providers/life_score_providers.dart';

class LifeScoreScreen extends ConsumerStatefulWidget {
  const LifeScoreScreen({super.key});
  @override
  ConsumerState<LifeScoreScreen> createState() => _LifeScoreScreenState();
}

class _LifeScoreScreenState extends ConsumerState<LifeScoreScreen> {
  String _series = 'total';

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final r = ref.watch(lifeScoreProvider);
    final change = ref.watch(lifeScoreWeeklyChangeProvider);
    final history = ref.watch(lifeScoreHistoryProvider).value ?? const [];
    final weights = ref.watch(prefsValueProvider).lifeScoreWeights.toMap();

    double? pick(LifeScoreEntry e) => switch (_series) {
          'finance' => e.finance?.toDouble(),
          'fitness' => e.fitness?.toDouble(),
          'habits' => e.habits?.toDouble(),
          'goalsTasks' => e.goalsTasks?.toDouble(),
          _ => e.total.toDouble(),
        };

    return PageScaffold(
      title: 'Life Score',
      actions: [IconButton(icon: const Icon(Icons.tune_rounded), onPressed: _editWeights)],
      children: [
        AppCard(
          gradient: true,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(children: [
            ProgressRing(
              value: r?.total == null ? null : r!.total! / 100,
              size: 170,
              stroke: 14,
              center: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(r?.total?.toString() ?? '—', style: t.displaySmall?.copyWith(fontSize: 48)),
                Text('из 100', style: t.labelMedium),
              ]),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              r?.total == null
                  ? 'Недостаточно данных ни по одному направлению'
                  : (change == null
                      ? 'Изменение за неделю появится, когда накопится история'
                      : '${change >= 0 ? '+' : ''}$change за неделю'),
              textAlign: TextAlign.center,
              style: t.titleSmall?.copyWith(
                  color: change == null ? p.textSecondary : (change >= 0 ? p.positive : p.negative)),
            ),
          ]),
        ),
        const SectionHeader('Расшифровка'),
        if (r != null)
          for (final c in r.components) ...[
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(c.title, style: t.titleSmall)),
                  Text(c.score?.toString() ?? 'нет данных',
                      style: t.titleSmall?.copyWith(color: c.score == null ? p.textSecondary : p.primary)),
                ]),
                const SizedBox(height: 4),
                Text(
                  c.score == null
                      ? 'Вес ${weights[c.key]}% перераспределён на другие направления'
                      : 'Вес ${weights[c.key]}% → фактически ${((r.effectiveWeights[c.key] ?? 0) * 100).round()}%',
                  style: t.bodySmall,
                ),
                if (c.score != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ProgressBar(c.score! / 100),
                ],
                for (final f in c.factors) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(children: [
                    Expanded(child: Text(f.label, style: t.bodyMedium)),
                    Text('${f.score}', style: t.labelLarge),
                  ]),
                  Text(f.detail, style: t.bodySmall),
                ],
              ]),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        const SectionHeader('История'),
        AppCard(
          child: Column(children: [
            Segmented<String>(
              value: _series,
              items: const {
                'total': 'Итог',
                'finance': 'Фин.',
                'fitness': 'Фит.',
                'habits': 'Прив.',
                'goalsTasks': 'Цели',
              },
              onChanged: (v) => setState(() => _series = v),
            ),
            const SizedBox(height: AppSpacing.md),
            TimeLineChart(
              points: [
                for (final e in history)
                  if (pick(e) != null) SeriesPoint(Dates.fromKey(e.dayKey), pick(e)!),
              ],
              minZero: true,
            ),
          ]),
        ),
        const SectionHeader('Как считается'),
        AppCard(
          child: Text(
            'Life Score = Финансы×${weights['finance']}% + Фитнес×${weights['fitness']}% + '
            'Привычки×${weights['habits']}% + Цели и задачи×${weights['goalsTasks']}%.\n\n'
            'Каждое направление — 0–100 и оценивает поведение, а не размер зарплаты, вес тела или сумму накоплений: '
            'норму сбережений, соблюдение бюджетов, платежи без просрочек, регулярность тренировок и замеров, '
            'выполнение привычек, задачи в срок и движение целей по графику.\n\n'
            'Нет данных ≠ 0: если по направлению ничего не записано, оно не штрафует, а его вес '
            'пропорционально перераспределяется на остальные. История сохраняется раз в день.',
            style: t.bodyMedium?.copyWith(color: p.textSecondary, height: 1.4),
          ),
        ),
      ],
    );
  }

  Future<void> _editWeights() async {
    final w = ref.read(prefsValueProvider).lifeScoreWeights;
    final c = {
      'finance': TextEditingController(text: '${w.finance}'),
      'fitness': TextEditingController(text: '${w.fitness}'),
      'habits': TextEditingController(text: '${w.habits}'),
      'goalsTasks': TextEditingController(text: '${w.goalsTasks}'),
    };
    const labels = {
      'finance': 'Финансы',
      'fitness': 'Фитнес',
      'habits': 'Привычки',
      'goalsTasks': 'Цели и задачи',
    };
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Веса Life Score',
        builder: (ctx) => Form(
              key: form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Проценты нормируются автоматически — сумма не обязана быть 100.',
                    style: Theme.of(ctx).textTheme.bodySmall),
                formGap,
                for (final e in c.entries) ...[
                  NumberField(
                    controller: e.value,
                    label: labels[e.key]!,
                    suffix: '%',
                    decimal: false,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 0 || n > 100 ? '0–100' : null;
                    },
                  ),
                  formGap,
                ],
                FilledButton(
                  onPressed: () async {
                    if (!form.currentState!.validate()) return;
                    final nw = LifeScoreWeights(
                      finance: int.parse(c['finance']!.text),
                      fitness: int.parse(c['fitness']!.text),
                      habits: int.parse(c['habits']!.text),
                      goalsTasks: int.parse(c['goalsTasks']!.text),
                    );
                    if (nw.finance + nw.fitness + nw.habits + nw.goalsTasks == 0) {
                      showSnack(ctx, 'Хотя бы один вес должен быть больше нуля', error: true);
                      return;
                    }
                    await ref.read(settingsRepositoryProvider).setWeights(nw);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
                TextButton(
                  onPressed: () async {
                    await ref.read(settingsRepositoryProvider).setWeights(LifeScoreWeights.defaults);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сбросить 20 / 30 / 30 / 20'),
                ),
              ]),
            ));
  }
}
