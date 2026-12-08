import 'package:material_ui/material_ui.dart';

/// Единственный источник цветов приложения. Компоненты берут цвета
/// только через [AppPalette.of] (ThemeExtension), а не из констант напрямую.
class AppColors {
  AppColors._();

  // Dark Premium (по ТЗ)
  static const background = Color(0xFF090B0A);
  static const surface = Color(0xFF131915);
  static const card = Color(0xFF19221C);
  static const primary = Color(0xFF65DD83);
  static const secondary = Color(0xFF2DAA59);
  static const text = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9BA79E);
  static const error = Color(0xFFF16B6B);
  static const warning = Color(0xFFE8B95B);
  static const info = Color(0xFF6FA8F5);

  // Light (дополнительная тема)
  static const lightBackground = Color(0xFFF4F7F5);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightText = Color(0xFF0E1511);
  static const lightTextSecondary = Color(0xFF5E6B62);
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

  /// Цвет «положительного» значения (доход, рост).
  Color get positive => primary;

  /// Цвет «отрицательного» значения (расход, падение).
  Color get negative => error;

  /// Палитра для категориальных графиков.
  List<Color> get chartSeries => [
        primary,
        info,
        warning,
        violet,
        pink,
        secondary,
        const Color(0xFF5FD3D3),
        textSecondary,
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
    divider: Color(0xFF2A372F),
    outline: Color(0xFF56685C),
    onPrimary: Color(0xFF06140A),
    violet: Color(0xFFB98AF0),
    pink: Color(0xFFF08AB4),
  );

  static const light = AppPalette(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    card: AppColors.lightCard,
    // Светлая тема: акценты затемнены до ≥ 4,5:1 на белом.
    primary: Color(0xFF1B7F40),
    secondary: Color(0xFF1B7F40),
    text: AppColors.lightText,
    textSecondary: AppColors.lightTextSecondary,
    error: Color(0xFFBF3A3A),
    warning: Color(0xFF8F650C),
    info: Color(0xFF2B62B8),
    divider: Color(0xFFE1E8E3),
    outline: Color(0xFF87938B),
    onPrimary: Color(0xFFFFFFFF),
    violet: Color(0xFF7A4FC4),
    pink: Color(0xFFB8457A),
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
