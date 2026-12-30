import 'package:material_ui/material_ui.dart';

/// Spacing scale based on a 4px grid matching the Figma Version 1 frames.
abstract final class FinovoSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  /// Horizontal screen gutter (`412px` screen with `380px` content column).
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: md);

  /// Standard card internal padding.
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
}

/// Border radius tokens for Finovo surfaces, fields, chips, and sheets.
abstract final class FinovoRadii {
  static const double xs = 8;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double sheet = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Component dimension constants pulled from Figma Version 1 metadata.
abstract final class FinovoSizes {
  static const double inputHeight = 42;
  static const double buttonHeight = 44;
  static const double segmentedHeight = 43;
  static const double frequencyPillHeight = 39;
  static const double filterBarHeight = 36;
  static const double quickAddHeight = 60;
  static const double bottomNavHeight = 68;
  static const double iconBoxSm = 30;
  static const double iconBoxMd = 40;
  static const double closeButton = 40;
  static const double toggleWidth = 64;
  static const double toggleHeight = 34;
  static const double dragHandleWidth = 48;
  static const double dragHandleHeight = 4;
  static const double maxContentWidth = 460;
}

/// Standard animation durations and curves.
abstract final class FinovoDurations {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration theme = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 520);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutQuart;
}
