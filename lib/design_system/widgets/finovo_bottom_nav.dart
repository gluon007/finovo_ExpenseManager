import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// Destination descriptor for [FinovoBottomNav].
class FinovoNavItem {
  const FinovoNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData? activeIcon;
}

/// Floating frosted pill bottom navigation bar matching Figma `BottomNav`.
class FinovoBottomNav extends StatelessWidget {
  const FinovoBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = defaultItems,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FinovoNavItem> items;

  static const List<FinovoNavItem> defaultItems = [
    FinovoNavItem(
      label: 'Dashboard',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    FinovoNavItem(
      label: 'History',
      icon: Icons.history_rounded,
    ),
    FinovoNavItem(
      label: 'Budgets',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    FinovoNavItem(
      label: 'Statistics',
      icon: Icons.trending_up_rounded,
    ),
    FinovoNavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: FinovoRadii.pillAll,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            height: FinovoSizes.bottomNavHeight,
            padding: const EdgeInsets.symmetric(horizontal: FinovoSpacing.sm),
            decoration: BoxDecoration(
              color: colors.navBackground,
              borderRadius: FinovoRadii.pillAll,
              border: Border.all(color: colors.navBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: colors.isDark ? 0.35 : 0.08,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavBarDestination(
                      item: items[i],
                      isActive: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarDestination extends StatelessWidget {
  const _NavBarDestination({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final FinovoNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final fg = isActive ? colors.primaryGreen : colors.textSecondary;

    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          height: FinovoSizes.bottomNavHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? (item.activeIcon ?? item.icon) : item.icon,
                color: fg,
                size: 24,
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: FinovoDurations.fast,
                curve: FinovoDurations.standard,
                width: isActive ? 20 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: colors.primaryGreen,
                  borderRadius: FinovoRadii.pillAll,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
