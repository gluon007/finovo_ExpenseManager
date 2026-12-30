import 'package:material_ui/material_ui.dart';

import 'app/screens/app_shell.dart';
import 'app/state/finovo_store.dart';
import 'design_system/design_system.dart';

void main() {
  runApp(const FinovoApp());
}

class FinovoApp extends StatefulWidget {
  const FinovoApp({super.key});

  @override
  State<FinovoApp> createState() => _FinovoAppState();
}

class _FinovoAppState extends State<FinovoApp> {
  final FinovoThemeController _themeController = FinovoThemeController();
  final FinovoStore _store = FinovoStore();

  @override
  void dispose() {
    _themeController.dispose();
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FinovoThemeScope(
      controller: _themeController,
      child: FinovoScope(
        store: _store,
        child: ListenableBuilder(
          listenable: _themeController,
          builder: (context, _) {
            return MaterialApp(
              title: 'Finovo',
              debugShowCheckedModeBanner: false,
              theme: FinovoTheme.light,
              darkTheme: FinovoTheme.dark,
              themeMode: _themeController.themeMode,
              themeAnimationDuration: FinovoDurations.theme,
              themeAnimationCurve: Curves.easeInOutCubic,
              themeAnimationStyle: const AnimationStyle(
                duration: FinovoDurations.theme,
                curve: Curves.easeInOutCubic,
              ),
              home: const FinovoAppShell(),
            );
          },
        ),
      ),
    );
  }
}
