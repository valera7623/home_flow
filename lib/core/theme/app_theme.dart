import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import 'app_colors.dart';

/// Спокойная Material 3 тема: много воздуха, мягкие скругления,
/// без ярких «ошибок» за несделанное.
abstract final class AppTheme {
  static ThemeMode themeModeOf(AppThemePref pref) {
    return switch (pref) {
      AppThemePref.light => ThemeMode.light,
      AppThemePref.dark => ThemeMode.dark,
      AppThemePref.system => ThemeMode.system,
    };
  }

  static ThemeData light() => _build(_lightScheme());

  static ThemeData dark() => _build(_darkScheme());

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = _text(base.textTheme, scheme);
    final radius = BorderRadius.circular(16);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkRipple.splashFactory,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          textStyle: text.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        selectedColor: scheme.primaryContainer,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLowest,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onSurface),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
      ),
    );
  }

  static TextTheme _text(TextTheme base, ColorScheme scheme) {
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        height: 1.18,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.22,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.25,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.3,
      ),
      bodyLarge: base.bodyLarge?.copyWith(color: scheme.onSurface, height: 1.5),
      bodyMedium: base.bodyMedium?.copyWith(
        color: scheme.onSurface,
        height: 1.45,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );
  }

  static ColorScheme _lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.sage,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.sageDark,
      onPrimary: Colors.white,
      primaryContainer: AppColors.sageSoft,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.sage,
      onSecondary: Colors.white,
      surface: AppColors.beige,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.warmGray,
      surfaceContainerLowest: AppColors.card,
      surfaceContainerLow: const Color(0xFFF8F4EE),
      surfaceContainer: AppColors.beigeDeep,
      surfaceContainerHigh: const Color(0xFFE8E1D6),
      outline: const Color(0xFFD4CBBF),
      outlineVariant: AppColors.line,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.card,
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.sage,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.sageNight,
      onPrimary: const Color(0xFF243026),
      primaryContainer: AppColors.sageNightDeep,
      onPrimaryContainer: const Color(0xFFE4EDE0),
      secondary: AppColors.sageNight,
      onSecondary: const Color(0xFF243026),
      surface: AppColors.night,
      onSurface: AppColors.nightInk,
      onSurfaceVariant: AppColors.nightGray,
      surfaceContainerLowest: const Color(0xFF161513),
      surfaceContainerLow: AppColors.nightRaised,
      surfaceContainer: const Color(0xFF322F2C),
      surfaceContainerHigh: const Color(0xFF3C3834),
      outline: const Color(0xFF4A453F),
      outlineVariant: const Color(0xFF3A3632),
      inverseSurface: AppColors.beige,
      onInverseSurface: AppColors.ink,
    );
  }
}
