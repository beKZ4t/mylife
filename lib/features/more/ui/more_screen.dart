import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final groups = <(String, List<(IconData, String, String, String, Color)>)>[
      (
        'Планирование',
        [
          (CupertinoIcons.flag_fill, 'Цели', 'Прогресс, этапы, история', '/more/goals', p.primary),
          (CupertinoIcons.square_list_fill, 'Задачи', 'Дедлайны, приоритеты, напоминания', '/more/tasks', p.info),
          (CupertinoIcons.calendar, 'Календарь', 'Все события в одном месте', '/more/calendar', p.warning),
        ]
      ),
      (
        'Аналитика',
        [
          (CupertinoIcons.chart_bar_alt_fill, 'Аналитика', 'Сводка по всем направлениям', '/more/analytics', p.secondary),
          (CupertinoIcons.speedometer, 'Life Score', 'Расшифровка, история, веса', '/life-score', p.primary),
        ]
      ),
      (
        'Приложение',
        [
          (CupertinoIcons.gear_alt_fill, 'Настройки', 'Профиль, тема, уведомления, курсы', '/more/settings', p.textSecondary),
          (CupertinoIcons.cloud_download_fill, 'Резервное копирование', 'Экспорт и импорт JSON', '/more/backup', p.info),
        ]
      ),
    ];
    return PageScaffold(
      title: 'Ещё',
      largeTitle: true,
      children: [
        for (final g in groups) ...[
          SectionHeader(g.$1),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < g.$2.length; i++) ...[
                ListRow(
                  leading: IconBubble(g.$2[i].$1, color: g.$2[i].$5, size: 36),
                  title: g.$2[i].$2,
                  subtitle: g.$2[i].$3,
                  onTap: () => context.go(g.$2[i].$4),
                ),
                if (i < g.$2.length - 1) const Divider(height: 1, indent: 48),
              ],
            ]),
          ),
        ],
      ],
    );
  }
}
