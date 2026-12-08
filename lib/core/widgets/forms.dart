import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../errors/domain_exception.dart';
import '../money/money.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';

/// Выполняет действие и показывает ошибку бизнес-правила пользователю.
/// Возвращает true при успехе.
Future<bool> runGuarded(BuildContext context, Future<void> Function() action,
    {String? success}) async {
  try {
    await action();
    if (success != null && context.mounted) showSnack(context, success);
    return true;
  } on DomainException catch (e) {
    if (context.mounted) showSnack(context, e.message, error: true);
  } catch (e) {
    if (context.mounted) showSnack(context, 'Ошибка: $e', error: true);
  }
  return false;
}

void showSnack(BuildContext context, String text, {bool error = false}) {
  final p = AppPalette.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline,
            color: error ? p.error : p.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ]),
    ));
}

/// Подтверждение удаления. Возвращает true, если пользователь согласился.
Future<bool> confirmDelete(BuildContext context,
    {required String title, String? message, String action = 'Удалить'}) async {
  final r = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
        CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action)),
      ],
    ),
  );
  return r ?? false;
}

/// Нижняя панель-форма с прокруткой и учётом клавиатуры.
Future<T?> showFormSheet<T>(BuildContext context,
    {required String title, required Widget Function(BuildContext) builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
          children: [
            Text(title, style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            builder(ctx),
          ],
        ),
      ),
    ),
  );
}

/// Поле суммы: ввод с запятой, проверка точности до тиына.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label = 'Сумма',
    this.currency = 'KZT',
    this.required = true,
    this.allowZero = false,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String currency;
  final bool required;
  final bool allowZero;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s-]'))],
      style: Theme.of(context).textTheme.titleMedium,
      decoration: InputDecoration(
          labelText: label, suffixText: Money.symbol(currency)),
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return required ? 'Введите сумму' : null;
        }
        final m = Money.parse(v);
        if (m == null) return 'Некорректная сумма (не более 2 знаков после запятой)';
        if (m < 0) return 'Сумма не может быть отрицательной';
        if (!allowZero && m == 0 && required) return 'Сумма должна быть больше нуля';
        return null;
      },
    );
  }
}

/// Числовое поле с произвольной точностью (кг, см, %, количество).
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.validator,
    this.decimal = true,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? Function(String?)? validator;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.,]' : r'[0-9]'))
      ],
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: validator,
    );
  }
}

/// Поле выбора даты (iOS-колесо в нижней панели).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.withTime = false,
    this.clearable = false,
    this.minimum,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool withTime;
  final bool clearable;
  final DateTime? minimum;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final text = value == null
        ? 'Не выбрано'
        : withTime
            ? '${Dates.long(value!)}, ${Dates.time(value!)}'
            : Dates.long(value!);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: clearable && value != null
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => onChanged(null))
              : Icon(Icons.calendar_today_outlined, size: 18, color: p.textSecondary),
        ),
        child: Text(text,
            style: TextStyle(color: value == null ? p.textSecondary : p.text)),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    var temp = value ?? DateTime.now();
    final r = await showModalBottomSheet<DateTime>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 220,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                    brightness: Theme.of(ctx).brightness,
                    textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: TextStyle(
                            color: AppPalette.of(ctx).text, fontSize: 20))),
                child: CupertinoDatePicker(
                  mode: withTime
                      ? CupertinoDatePickerMode.dateAndTime
                      : CupertinoDatePickerMode.date,
                  use24hFormat: true,
                  initialDateTime: temp,
                  minimumDate: minimum,
                  onDateTimeChanged: (d) => temp = d,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, temp),
                  child: const Text('Готово')),
            ),
          ],
        ),
      ),
    );
    if (r != null) {
      onChanged(withTime ? r : DateTime(r.year, r.month, r.day));
    }
  }
}

/// Универсальный выпадающий список.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final T? value;
  final Map<T, String> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: items.containsKey(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      dropdownColor: AppPalette.of(context).surface,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      items: [
        for (final e in items.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: onChanged,
      validator: validator,
    );
  }
}

/// Поле текста с автоподсказками (банки, категории задач).
class SuggestField extends StatelessWidget {
  const SuggestField({
    super.key,
    required this.controller,
    required this.label,
    required this.suggestions,
  });

  final TextEditingController controller;
  final String label;
  final List<String> suggestions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
            controller: controller, decoration: InputDecoration(labelText: label)),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in suggestions)
                ActionChip(
                  label: Text(s),
                  onPressed: () => controller.text = s,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

const formGap = SizedBox(height: AppSpacing.md);
