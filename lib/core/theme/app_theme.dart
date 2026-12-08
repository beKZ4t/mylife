import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Токены отступов и радиусов — используются всеми компонентами.
class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const screen = 16.0;
}

class AppRadius {
  AppRadius._();
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const pill = 100.0;
}

class AppDurations {
  AppDurations._();
  static const fast = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 700);
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);
  static ThemeData light() => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette p, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.secondary,
      onSecondary: p.onPrimary,
      error: p.error,
      onError: const Color(0xFF1A0606),
      surface: p.surface,
      onSurface: p.text,
      surfaceContainerHighest: p.card,
      onSurfaceVariant: p.textSecondary,
      outline: p.divider,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      // iOS-приложение — системный SF Pro; в вебе его нет, поэтому
      // встроенный Inter (близок к SF, есть кириллица и знак ₸).
      fontFamily: kIsWeb ? 'Inter' : '.SF Pro Text',
      platform: TargetPlatform.iOS,
      extensions: [p],
      // Видимая обратная связь на нажатие (раньше её не было вовсе).
      splashFactory: InkRipple.splashFactory,
      splashColor: p.primary.withValues(alpha: 0.10),
      highlightColor: p.text.withValues(alpha: 0.05),
    );

    // Табличные цифры: суммы и счётчики не «прыгают» по ширине.
    const tnum = [FontFeature.tabularFigures()];
    final t0 = base.textTheme.apply(bodyColor: p.text, displayColor: p.text);
    TextStyle? n(TextStyle? s) => s?.copyWith(fontFeatures: tnum);
    final t = t0.copyWith(
      displayLarge: n(t0.displayLarge),
      displayMedium: n(t0.displayMedium),
      displaySmall: n(t0.displaySmall),
      headlineLarge: n(t0.headlineLarge),
      headlineMedium: n(t0.headlineMedium),
      headlineSmall: n(t0.headlineSmall),
      titleLarge: n(t0.titleLarge),
      titleMedium: n(t0.titleMedium),
      titleSmall: n(t0.titleSmall),
      bodyLarge: n(t0.bodyLarge),
      bodyMedium: n(t0.bodyMedium),
      bodySmall: n(t0.bodySmall),
      labelLarge: n(t0.labelLarge),
      labelMedium: n(t0.labelMedium),
      labelSmall: n(t0.labelSmall),
    );
    final textTheme = t.copyWith(
      displaySmall: t.displaySmall?.copyWith(
          fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -1.2),
      headlineMedium: t.headlineMedium?.copyWith(
          fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.6),
      headlineSmall: t.headlineSmall?.copyWith(
          fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleLarge: t.titleLarge?.copyWith(
          fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -0.3),
      titleMedium: t.titleMedium?.copyWith(
          fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2),
      titleSmall: t.titleSmall?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 16),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 14),
      bodySmall: t.bodySmall?.copyWith(fontSize: 13, height: 1.35, color: p.textSecondary),
      labelLarge: t.labelLarge?.copyWith(
          fontSize: 15, fontWeight: FontWeight.w600),
      labelMedium: t.labelMedium?.copyWith(
          fontSize: 13, fontWeight: FontWeight.w500, color: p.textSecondary),
      labelSmall: t.labelSmall?.copyWith(
          fontSize: 11,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
          color: p.textSecondary),
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(color: p.outline),
    );

    return base.copyWith(
      textTheme: textTheme,
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: b,
        primaryColor: p.primary,
        scaffoldBackgroundColor: p.background,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: p.text,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 0.6),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.primary.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: s.contains(WidgetState.selected)
                  ? p.primary
                  : p.textSecondary,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected)
                  ? p.primary
                  : p.textSecondary,
            )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
            borderSide: BorderSide(color: p.primary, width: 1.4)),
        errorBorder:
            inputBorder.copyWith(borderSide: BorderSide(color: p.error)),
        labelStyle: TextStyle(color: p.textSecondary),
        hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.7)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          minimumSize: const Size.fromHeight(50),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.text,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: p.outline),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.primary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.primary.withValues(alpha: 0.18),
        side: BorderSide(color: p.divider),
        labelStyle: TextStyle(color: p.text, fontSize: 13),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.textSecondary,
        textColor: p.text,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? p.primary : p.divider),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? p.primary.withValues(alpha: 0.18)
                  : p.surface),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? p.primary : p.text),
          side: WidgetStateProperty.all(BorderSide(color: p.divider)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.card,
        contentTextStyle: TextStyle(color: p.text),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
          color: p.primary, linearTrackColor: p.divider),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
