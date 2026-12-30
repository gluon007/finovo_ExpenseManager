import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// Exact 64×34 animated pill Dark/Light toggle matching Figma `Theme Toggle`.
class FinovoThemeToggle extends StatelessWidget {
  const FinovoThemeToggle({
    super.key,
    required this.isDark,
    required this.onChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final trackColor = isDark ? colors.elevated : colors.primaryGreen;
    final borderColor = isDark ? colors.border : colors.primaryGreen;
    final thumbColor = isDark ? colors.background : Colors.white;
    final iconColor = isDark ? colors.textPrimary : const Color(0xFFF59E0B);

    return Semantics(
      toggled: isDark,
      label: isDark ? 'Dark mode enabled' : 'Light mode enabled',
      child: GestureDetector(
        onTap: () => onChanged(!isDark),
        child: AnimatedContainer(
          duration: FinovoDurations.theme,
          curve: Curves.easeInOutCubic,
          width: FinovoSizes.toggleWidth,
          height: FinovoSizes.toggleHeight,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: FinovoRadii.pillAll,
            border: Border.all(color: borderColor),
          ),
          child: AnimatedAlign(
            duration: FinovoDurations.theme,
            curve: Curves.easeInOutCubic,
            alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: thumbColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: FinovoDurations.fast,
                child: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  key: ValueKey(isDark),
                  size: 15,
                  color: iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact pill switch matching Finovo Settings notification toggles.
class FinovoSwitch extends StatelessWidget {
  const FinovoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: FinovoDurations.fast,
        curve: FinovoDurations.standard,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? colors.primaryGreen : colors.elevated,
          borderRadius: FinovoRadii.pillAll,
          border: Border.all(
            color: value ? colors.primaryGreen : colors.border,
          ),
        ),
        child: AnimatedAlign(
          duration: FinovoDurations.fast,
          curve: FinovoDurations.standard,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
