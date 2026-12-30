import 'package:material_ui/material_ui.dart';

/// Typography tokens mirroring the Finovo Figma text styles (Inter family).
///
/// Numeric displays apply [FontFeature.tabularFigures] so currency values
/// remain visually aligned across lists and live updates.
///
/// Note: To guarantee exact Inter glyph rendering offline, bundle the Inter
/// `.ttf` weights in `pubspec.yaml` under `family: Inter`.
abstract final class FinovoTypography {
  static const String fontFamily = 'Inter';

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// 48px Bold — Hero balance / remaining budget figure.
  static const TextStyle heading1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -1.0,
    fontFeatures: tabularFigures,
  );

  /// 32px SemiBold — Section/screen hero totals.
  static const TextStyle heading2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 1.1,
    letterSpacing: -0.5,
    fontFeatures: tabularFigures,
  );

  /// 24px SemiBold — Modal / sheet header title.
  static const TextStyle heading3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.3,
  );

  /// 18px Medium — Screen titles, card headers, grouped headers.
  static const TextStyle heading4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.25,
    letterSpacing: -0.1,
  );

  /// 16px SemiBold — Subheaders, emphasized rows, month group titles.
  static const TextStyle heading5 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  /// 18px Regular — Large body copy.
  static const TextStyle bodyL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  /// 16px Regular — Default body copy, list titles.
  static const TextStyle bodyM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  /// 14px Regular — Secondary copy, input hints, subtitles.
  static const TextStyle bodyS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  /// 14px Medium — Field labels, pill labels, metadata.
  static const TextStyle labelM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  /// 12px Medium — Category tile labels, percentages, timestamps.
  static const TextStyle labelS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  /// 14px SemiBold — Primary and secondary button text.
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  /// 16px SemiBold tabular — Currency values in rows and cards.
  static const TextStyle amount = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: tabularFigures,
  );

  /// Builds a Flutter [TextTheme] colored for the provided primary & secondary inks.
  static TextTheme textTheme({
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    return TextTheme(
      displayLarge: heading1.copyWith(color: primaryColor),
      displayMedium: heading2.copyWith(color: primaryColor),
      headlineMedium: heading3.copyWith(color: primaryColor),
      titleLarge: heading4.copyWith(color: primaryColor),
      titleMedium: heading5.copyWith(color: primaryColor),
      bodyLarge: bodyL.copyWith(color: primaryColor),
      bodyMedium: bodyM.copyWith(color: primaryColor),
      bodySmall: bodyS.copyWith(color: secondaryColor),
      labelLarge: button.copyWith(color: primaryColor),
      labelMedium: labelM.copyWith(color: primaryColor),
      labelSmall: labelS.copyWith(color: secondaryColor),
    );
  }
}
