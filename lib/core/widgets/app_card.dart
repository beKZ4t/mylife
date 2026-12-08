import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Базовая карточка: скругления, фон и нажатие с лёгкой анимацией масштаба.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.gradient = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;

  /// Тонкий зелёный градиент для акцентных карточек.
  final bool gradient;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // Нажатие — лёгкое осветление фона (без масштабирования: дешевле
    // для отрисовки в браузере и не «дёргает» содержимое).
    final box = Container(
        width: double.infinity,
        padding: widget.padding,
        // Плоская карточка без рамок и градиентов (минимализм, дешевле рисовать).
        decoration: BoxDecoration(
          color: _pressed ? Color.alphaBlend(p.text.withValues(alpha: 0.06), widget.color ?? p.card) : (widget.color ?? p.card),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: widget.child,
    );
    if (widget.onTap == null) return box;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: box,
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, AppSpacing.xl, 4, AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(title.toUpperCase(), style: t.labelSmall)),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(action!,
                  style: t.labelMedium?.copyWith(
                      color: AppPalette.of(context).primary,
                      fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

/// Пара «подпись — значение» для карточек.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.valueColor,
    this.captionColor,
    this.large = false,
  });

  final String label;
  final String value;
  final String? caption;
  final Color? valueColor;
  final Color? captionColor;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // В узких колонках (2–3 метрики в ряд) подпись может занять 2 строки.
        // Высота под 2 строки резервируется всегда, чтобы значения соседних
        // метрик стояли на одной линии. Во всю ширину — одна строка.
        LayoutBuilder(builder: (context, c) {
          final style = t.labelMedium!;
          final narrow = c.maxWidth < 200;
          final text = Text(label,
              style: style, maxLines: narrow ? 2 : 1, overflow: TextOverflow.ellipsis);
          if (!narrow) return text;
          final lineH = MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.3;
          return SizedBox(
              height: lineH * 2,
              child: Align(alignment: Alignment.bottomLeft, child: text));
        }),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value,
              style: (large ? t.headlineSmall : t.titleMedium)
                  ?.copyWith(color: valueColor ?? p.text)),
        ),
        if (caption != null) ...[
          const SizedBox(height: 2),
          Text(caption!,
              style: t.bodySmall?.copyWith(color: captionColor ?? p.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: p.primary, size: 30),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: t.titleMedium, textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(message!,
                style: t.bodyMedium?.copyWith(color: p.textSecondary),
                textAlign: TextAlign.center),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 220,
              child: FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Маленький цветной бейдж статуса.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppPalette.of(context).primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(text,
          style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

/// Горизонтальная полоса прогресса.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, this.color, this.height = 6});
  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // Скругление средствами самого индикатора — без слоя обрезки (ClipRRect),
    // который в браузере дорого перерисовывать.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: AppDurations.normal,
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => LinearProgressIndicator(
        value: v,
        minHeight: height,
        borderRadius: BorderRadius.circular(height),
        backgroundColor: p.divider,
        color: color ?? p.primary,
      ),
    );
  }
}

/// Иконка в цветном круге (строки списков).
class IconBubble extends StatelessWidget {
  const IconBubble(this.icon, {super.key, this.color, this.size = 40});
  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Монохромная иконка: цвет передаётся только для ошибок (красный),
    // остальные акценты не раскрашивают иконки.
    final p = AppPalette.of(context);
    final c = color == p.error ? p.error : p.text;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: c.withValues(alpha: 0.85), size: size * 0.5),
    );
  }
}
