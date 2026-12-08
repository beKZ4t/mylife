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

  /// Цвет «положительного» значения (доход, рост).
  Color get positive => primary;

  /// Цвет «отрицательного» значения (расход, падение).
  Color get negative => error;

  /// Палитра для категориальных графиков.
  List<Color> get chartSeries => [
        primary,
        info,
        warning,
        const Color(0xFFB98AF0),
        const Color(0xFFF08AB4),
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
    divider: Color(0xFF243028),
  );

  static const light = AppPalette(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    card: AppColors.lightCard,
    primary: AppColors.secondary,
    secondary: AppColors.secondary,
    text: AppColors.lightText,
    textSecondary: AppColors.lightTextSecondary,
    error: Color(0xFFD84B4B),
    warning: Color(0xFFC08A1E),
    info: Color(0xFF3B78D8),
    divider: Color(0xFFE1E8E3),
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
    );
  }
}
