import 'package:material_ui/material_ui.dart';

/// Holds and toggles the active [ThemeMode], defaulting to [ThemeMode.dark]
/// to match the Finovo Version 1 specification.
class FinovoThemeController extends ChangeNotifier {
  FinovoThemeController({ThemeMode initialMode = ThemeMode.dark})
    : _themeMode = initialMode;

  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  void setDark(bool isDark) {
    final next = isDark ? ThemeMode.dark : ThemeMode.light;
    if (next == _themeMode) return;
    _themeMode = next;
    notifyListeners();
  }

  void toggle() => setDark(!isDark);
}

/// Provides a [FinovoThemeController] to descendant widgets.
class FinovoThemeScope extends InheritedNotifier<FinovoThemeController> {
  const FinovoThemeScope({
    super.key,
    required FinovoThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static FinovoThemeController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<FinovoThemeScope>();
    assert(
      scope != null && scope.notifier != null,
      'No FinovoThemeScope found in context.',
    );
    return scope!.notifier!;
  }
}
