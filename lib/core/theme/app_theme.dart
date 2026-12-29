import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/routing/smooth_page_transitions.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(
    ColorScheme.fromSeed(seedColor: AppColors.blue).copyWith(
      primary: AppColors.teal,
      onPrimary: Colors.white,
      primaryContainer: AppColors.paleSky,
      onPrimaryContainer: AppColors.navy,
      secondary: AppColors.blue,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.grey,
      outline: AppColors.border,
      error: AppColors.error,
    ),
  );

  static final ThemeData dark = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.cyan,
      onPrimary: AppColors.night,
      primaryContainer: AppColors.nightRaised,
      onPrimaryContainer: AppColors.paleSky,
      secondary: AppColors.sky,
      onSecondary: AppColors.night,
      surface: AppColors.night,
      onSurface: Colors.white,
      onSurfaceVariant: const Color(0xFFB4C6DA),
      outline: AppColors.nightBorder,
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    final isDark = colors.brightness == Brightness.dark;
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: isDark ? AppColors.night : AppColors.mist,
      // iPhones and Macs keep their own transition, with its swipe to go back.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          ...const PageTransitionsTheme().builders,
          TargetPlatform.android: const SmoothPageTransitionsBuilder(),
          TargetPlatform.windows: const SmoothPageTransitionsBuilder(),
          TargetPlatform.linux: const SmoothPageTransitionsBuilder(),
        },
      ),
      fontFamily: 'Lato',
      fontFamilyFallback: const ['sans-serif'],
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: TextStyle(
          color: colors.onSurfaceVariant.withValues(alpha: 0.75),
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
        errorMaxLines: 3,
        border: border(colors.outline),
        enabledBorder: border(colors.outline),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.nightRaised : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark ? AppColors.nightBorder : const Color(0xFFDCE8F0),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.nightBorder : const Color(0xFFDCE8F0),
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.primary,
        titleTextStyle: TextStyle(
          fontFamily: 'Lato',
          color: colors.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: 'Lato',
          color: colors.onSurfaceVariant,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.nightRaised : Colors.white,
        selectedColor: isDark ? AppColors.teal : AppColors.paleSky,
        checkmarkColor: colors.onPrimaryContainer,
        side: BorderSide(color: colors.outline),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontFamily: 'Lato',
          color: colors.onSurface,
          fontSize: 14,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? AppColors.nightRaised : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: const TextStyle(
            fontFamily: 'Lato',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
