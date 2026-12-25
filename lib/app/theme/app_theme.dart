import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';

/// Sizes and text styles from the design.
abstract final class AppTheme {
  static const fontFamily = 'HankenGrotesk';

  static const double cardRadius = 16;
  static const double rowRadius = 14;
  static const double buttonRadius = 12;
  static const double sheetRadius = 24;

  /// Side padding of the main screens.
  static const double pagePadding = 20;

  /// Height of icon buttons and touch targets.
  static const double touchTarget = 44;

  /// Height of the main (red) buttons.
  static const double primaryButtonHeight = 54;

  // Text styles --------------------------------------------------------------

  /// "Files", "Search", "Tools".
  static const screenTitle = TextStyle(
    fontSize: 34,
    height: 44 / 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.68,
    color: AppColors.textPrimary,
  );

  /// Title of sub-screens ("Merge files", "3 selected").
  static const subScreenTitle = TextStyle(
    fontSize: 19,
    height: 24 / 19,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// File names in lists.
  static const itemTitle = TextStyle(
    fontSize: 16,
    height: 21 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// "12 pages, 1.4 MB, today".
  static const meta = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    color: AppColors.textSecondary,
  );

  /// Sort button, breadcrumb, folder names.
  static const label = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Section titles inside screens ("Pages", "Convert").
  static const sectionTitle = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// Longer explanation text.
  static const body = TextStyle(
    fontSize: 16,
    height: 23 / 16,
    color: AppColors.textSecondary,
  );

  /// Labels under icons in action bars and navigation.
  static const iconLabel = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      primary: AppColors.accent,
      surface: AppColors.surface,
    );
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
    );
    final text = base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: text.copyWith(
        displaySmall: screenTitle,
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 64,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(sheetRadius)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.accent,
        thumbColor: AppColors.accent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.dark,
      ),
    );
  }
}
