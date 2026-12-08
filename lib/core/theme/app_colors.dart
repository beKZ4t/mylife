import 'package:material_ui/material_ui.dart';

/// Единственный источник цветов приложения. Компоненты берут цвета
/// только через [AppPalette.of] (ThemeExtension), а не из констант напрямую.
class AppColors {
  AppColors._();

  // Монохром + один акцент. Цвет несёт смысл только там, где он нужен:
  // акцент — главное действие и прогресс, красный — ошибки и удаление.
  static const background = Color(0xFF000000);
  static const surface = Color(0xFF121214);
  static const card = Color(0xFF1C1C1E);
  static const primary = Color(0xFF65DD83);
  static const secondary = Color(0xFF8E8E93);
  static const text = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF8E8E93);
  static const error = Color(0xFFF16B6B);
  static const warning = Color(0xFFE8B95B);
  static const info = Color(0xFFD1D1D6);

  static const lightBackground = Color(0xFFF2F2F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightText = Color(0xFF000000);
  static const lightTextSecondary = Color(0xFF6C6C70);
}

// Контраст (WCAG): основной/вторичный текст ≥ 4,5:1 к фону и карточкам
// в обеих темах; [AppPalette.outline] (границы полей ввода) ≥ 3:1 к фону
// листа. Проверено расчётом при подборе значений.

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.card,
    required this.primary,
    required this.secondary,
    required this.text,
    required this.textSecondary,
    required this.error,
    required this.warning,
    required this.info,
    required this.divider,
    required this.outline,
    required this.onPrimary,
    required this.violet,
    required this.pink,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color primary;
  final Color secondary;
  final Color text;
  final Color textSecondary;
  final Color error;
  final Color warning;
  final Color info;
  final Color divider;

  /// Граница интерактивных полей (≥ 3:1 к фону).
  final Color outline;

  /// Текст и иконки поверх [primary].
  final Color onPrimary;

  /// Дополнительные акценты (задачи, рассрочки, графики).
  final Color violet;
  final Color pink;

  /// «Положительное» значение (доход, рост) — акцент.
  Color get positive => primary;

  /// «Отрицательное» значение (расход) — нейтральный текст со знаком «−»,
  /// без красного: красный оставлен для ошибок и удаления.
  Color get negative => text;

  /// Палитра для категориальных графиков.
  /// Монохромная шкала: акцент + оттенки серого (подписи у графиков есть).
  List<Color> get chartSeries => [
        primary,
        text,
        info,
        textSecondary,
        violet,
        pink,
        divider,
        outline,
      ];

  static const dark = AppPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    card: AppColors.card,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    text: AppColors.text,
    textSecondary: AppColors.textSecondary,
    error: AppColors.error,
    warning: AppColors.warning,
    info: AppColors.info,
    divider: Color(0xFF2C2C2E),
    outline: Color(0xFF6E6E73),
    onPrimary: Color(0xFF06140A),
    violet: Color(0xFFAEAEB2),
    pink: Color(0xFF636366),
  );

  static const light = AppPalette(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    card: AppColors.lightCard,
    // Светлая тема: акценты затемнены до ≥ 4,5:1 на белом.
    primary: Color(0xFF1B7F40),
    secondary: AppColors.lightTextSecondary,
    text: AppColors.lightText,
    textSecondary: AppColors.lightTextSecondary,
    error: Color(0xFFBF3A3A),
    warning: Color(0xFF8F650C),
    info: Color(0xFF3A3A3C),
    divider: Color(0xFFE5E5EA),
    outline: Color(0xFF8E8E93),
    onPrimary: Color(0xFFFFFFFF),
    violet: Color(0xFF48484A),
    pink: Color(0xFFAEAEB2),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? dark;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      card: l(card, other.card),
      primary: l(primary, other.primary),
      secondary: l(secondary, other.secondary),
      text: l(text, other.text),
      textSecondary: l(textSecondary, other.textSecondary),
      error: l(error, other.error),
      warning: l(warning, other.warning),
      info: l(info, other.info),
      divider: l(divider, other.divider),
      outline: l(outline, other.outline),
      onPrimary: l(onPrimary, other.onPrimary),
      violet: l(violet, other.violet),
      pink: l(pink, other.pink),
    );
  }
}
