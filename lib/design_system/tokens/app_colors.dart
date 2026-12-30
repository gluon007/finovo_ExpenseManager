import 'package:material_ui/material_ui.dart';

/// Semantic and brand color tokens for the Finovo design system.
///
/// Values are sourced from the live Figma variables on the Version 1 screens,
/// supplemented by the COLORS and Brand Visual Identity boards for soft
/// semantic backgrounds and category chart accents.
@immutable
class FinovoColors extends ThemeExtension<FinovoColors> {
  const FinovoColors({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.elevated,
    required this.border,
    required this.primaryGreen,
    required this.darkGreen,
    required this.greenSoftBg,
    required this.red,
    required this.redSoftBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.muted,
    required this.navBackground,
    required this.navBorder,
    required this.onAccent,
  });

  // ── Static Brand & Chart Constants ─────────────────────────────────────────
  static const Color brandEmerald = Color(0xFF10B981);
  static const Color brandForestGreen = Color(0xFF047857);
  static const Color brandBlue = Color(0xFF3B70DE);
  static const Color brandNavy = Color(0xFF21236B);
  static const Color brandDeepNavy = Color(0xFF252B36);

  /// Ordered palette for spending donut charts and category badges.
  static const Color catUtilities = Color(0xFF047857);
  static const Color catGroceries = Color(0xFF10B981);
  static const Color catShopping = Color(0xFF2DD4BF);
  static const Color catTransport = Color(0xFF3B82F6);
  static const Color catFood = Color(0xFF818CF8);
  static const Color catEntertainment = Color(0xFFC084FC);
  static const Color catHealth = Color(0xFFF472B6);
  static const Color catOthers = Color(0xFFFB7185);
  static const Color catHousing = Color(0xFF38BDF8);
  static const Color catEducation = Color(0xFFFBBF24);
  static const Color catTravel = Color(0xFF60A5FA);
  static const Color catGifts = Color(0xFFA78BFA);

  static const List<Color> chartPalette = [
    catUtilities,
    catGroceries,
    catShopping,
    catTransport,
    catFood,
    catEntertainment,
    catHealth,
    catOthers,
  ];

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [brandNavy, brandBlue, brandEmerald],
  );

  // ── Dark & Light Semantic Presets ──────────────────────────────────────────
  static const FinovoColors dark = FinovoColors(
    brightness: Brightness.dark,
    background: Color(0xFF0F1115),
    surface: Color(0xFF171A21),
    elevated: Color(0xFF252B36),
    border: Color(0xFF363C49),
    primaryGreen: Color(0xFF10B981),
    darkGreen: Color(0xFF047857),
    greenSoftBg: Color(0xFF163D2A),
    red: Color(0xFFEF4444),
    redSoftBg: Color(0xFF3A1F1F),
    textPrimary: Color(0xFFE5E7EB),
    textSecondary: Color(0xFF9CA3AF),
    muted: Color(0xFF666D7A),
    navBackground: Color(0xE01E232D),
    navBorder: Color(0x40FFFFFF),
    onAccent: Color(0xFFFFFFFF),
  );

  static const FinovoColors light = FinovoColors(
    brightness: Brightness.light,
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    primaryGreen: Color(0xFF10B981),
    darkGreen: Color(0xFF047857),
    greenSoftBg: Color(0xFFE8F6ED),
    red: Color(0xFFDC2626),
    redSoftBg: Color(0xFFFCEAEA),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    muted: Color(0xFF94A3B8),
    navBackground: Color(0xEBFFFFFF),
    navBorder: Color(0xFFE2E8F0),
    onAccent: Color(0xFFFFFFFF),
  );

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color elevated;
  final Color border;
  final Color primaryGreen;
  final Color darkGreen;
  final Color greenSoftBg;
  final Color red;
  final Color redSoftBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color muted;
  final Color navBackground;
  final Color navBorder;
  final Color onAccent;

  bool get isDark => brightness == Brightness.dark;

  /// Convenience accessor from any [BuildContext].
  static FinovoColors of(BuildContext context) {
    final ext = Theme.of(context).extension<FinovoColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  FinovoColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? elevated,
    Color? border,
    Color? primaryGreen,
    Color? darkGreen,
    Color? greenSoftBg,
    Color? red,
    Color? redSoftBg,
    Color? textPrimary,
    Color? textSecondary,
    Color? muted,
    Color? navBackground,
    Color? navBorder,
    Color? onAccent,
  }) {
    return FinovoColors(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
      primaryGreen: primaryGreen ?? this.primaryGreen,
      darkGreen: darkGreen ?? this.darkGreen,
      greenSoftBg: greenSoftBg ?? this.greenSoftBg,
      red: red ?? this.red,
      redSoftBg: redSoftBg ?? this.redSoftBg,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      muted: muted ?? this.muted,
      navBackground: navBackground ?? this.navBackground,
      navBorder: navBorder ?? this.navBorder,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  FinovoColors lerp(covariant ThemeExtension<FinovoColors>? other, double t) {
    if (other is! FinovoColors) return this;
    return FinovoColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      primaryGreen: Color.lerp(primaryGreen, other.primaryGreen, t)!,
      darkGreen: Color.lerp(darkGreen, other.darkGreen, t)!,
      greenSoftBg: Color.lerp(greenSoftBg, other.greenSoftBg, t)!,
      red: Color.lerp(red, other.red, t)!,
      redSoftBg: Color.lerp(redSoftBg, other.redSoftBg, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      navBorder: Color.lerp(navBorder, other.navBorder, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

/// Shorthand getter `context.finovoColors`.
extension FinovoColorsContext on BuildContext {
  FinovoColors get finovoColors => FinovoColors.of(this);
}
