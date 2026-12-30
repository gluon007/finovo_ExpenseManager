import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Builds Material 3 [ThemeData] configured with Finovo design tokens for both
/// dark and light appearances.
abstract final class FinovoTheme {
  static ThemeData get dark => _build(FinovoColors.dark);
  static ThemeData get light => _build(FinovoColors.light);

  static ThemeData _build(FinovoColors colors) {
    final isDark = colors.isDark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: colors.primaryGreen,
      brightness: colors.brightness,
      primary: colors.primaryGreen,
      onPrimary: colors.onAccent,
      primaryContainer: colors.greenSoftBg,
      onPrimaryContainer: isDark ? colors.primaryGreen : colors.darkGreen,
      secondary: colors.darkGreen,
      onSecondary: colors.onAccent,
      secondaryContainer: colors.elevated,
      onSecondaryContainer: colors.textPrimary,
      error: colors.red,
      onError: colors.onAccent,
      errorContainer: colors.redSoftBg,
      onErrorContainer: colors.red,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerLowest: colors.background,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.elevated,
      surfaceContainerHigh: colors.elevated,
      surfaceContainerHighest: colors.border,
      outline: colors.border,
      outlineVariant: colors.border.withValues(alpha: 0.6),
    );

    final textTheme = FinovoTypography.textTheme(
      primaryColor: colors.textPrimary,
      secondaryColor: colors.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      fontFamily: FinovoTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      dividerColor: colors.border,
      textTheme: textTheme,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: FinovoTypography.heading4.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: FinovoRadii.lgAll,
          side: BorderSide(color: colors.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primaryGreen,
          foregroundColor: colors.onAccent,
          elevation: 0,
          minimumSize: const Size(0, FinovoSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: FinovoSpacing.md),
          shape: const RoundedRectangleBorder(borderRadius: FinovoRadii.mdAll),
          textStyle: FinovoTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(0, FinovoSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: FinovoSpacing.md),
          side: BorderSide(color: colors.border),
          shape: const RoundedRectangleBorder(borderRadius: FinovoRadii.mdAll),
          textStyle: FinovoTypography.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FinovoSpacing.md,
          vertical: FinovoSpacing.sm,
        ),
        hintStyle: FinovoTypography.bodyS.copyWith(color: colors.muted),
        border: OutlineInputBorder(
          borderRadius: FinovoRadii.mdAll,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: FinovoRadii.mdAll,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: FinovoRadii.mdAll,
          borderSide: BorderSide(color: colors.primaryGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: FinovoRadii.mdAll,
          borderSide: BorderSide(color: colors.red),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: FinovoRadii.sheetTop),
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.elevated,
        contentTextStyle: FinovoTypography.bodyS.copyWith(
          color: colors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: FinovoRadii.mdAll,
          side: BorderSide(color: colors.border),
        ),
      ),
    );
  }
}
