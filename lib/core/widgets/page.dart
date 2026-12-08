import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Экран со стандартным заголовком и прокручиваемым списком.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.fab,
    this.largeTitle = false,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? fab;
  final bool largeTitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      floatingActionButton: fab,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          if (largeTitle)
            SliverAppBar(
              pinned: true,
              expandedHeight: 96,
              actions: actions,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsetsDirectional.only(start: 16, bottom: 12),
                centerTitle: false,
                title: Text(title, style: t.headlineSmall),
              ),
            )
          else
            SliverAppBar(pinned: true, title: Text(title), actions: actions),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 120),
            sliver: SliverList(delegate: SliverChildListDelegate(children)),
          ),
        ],
      ),
    );
  }
}

/// Унифицированная обработка AsyncValue: загрузка, ошибка, данные.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.builder});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Ошибка загрузки: $e',
            style: TextStyle(color: AppPalette.of(context).error)),
      ),
    );
  }
}

/// Строка списка в стиле iOS.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.trailingSub,
    this.onTap,
    this.trailingColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final String? trailing;
  final String? trailingSub;
  final Color? trailingColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: t.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(trailing!,
                      style: t.titleSmall?.copyWith(color: trailingColor ?? p.text)),
                  if (trailingSub != null)
                    Text(trailingSub!, style: t.bodySmall),
                ],
              ),
            if (onTap != null && trailing == null)
              Icon(CupertinoIcons.chevron_right, size: 16, color: p.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Сегментный переключатель в стиле iOS.
class Segmented<T extends Object> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SizedBox(
      width: double.infinity,
      child: CupertinoSlidingSegmentedControl<T>(
        groupValue: value,
        backgroundColor: p.surface,
        thumbColor: p.card,
        children: {
          for (final e in items.entries)
            e.key: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Text(e.value,
                  style: TextStyle(
                      fontSize: 13,
                      color: e.key == value ? p.primary : p.textSecondary,
                      fontWeight: FontWeight.w600)),
            ),
        },
        onValueChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}
