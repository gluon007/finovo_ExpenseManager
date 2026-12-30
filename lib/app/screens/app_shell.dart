import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../state/finovo_store.dart';
import '../widgets/finovo_modals.dart';
import 'budget_page.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'settings_page.dart';
import 'statistics_page.dart';

/// Root 5-tab application shell matching the Finovo Version 1 mobile layout.
///
/// Hosts:
/// 0. Homepage / Dashboard
/// 1. History
/// 2. Budget Management
/// 3. Statistics
/// 4. Settings
class FinovoAppShell extends StatefulWidget {
  const FinovoAppShell({super.key});

  @override
  State<FinovoAppShell> createState() => _FinovoAppShellState();
}

class _FinovoAppShellState extends State<FinovoAppShell> {
  final PageController _pageController = PageController();
  int _tabIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToTab(int index) {
    if (index == _tabIndex) return;
    setState(() => _tabIndex = index);
    _pageController.animateToPage(
      index,
      duration: FinovoDurations.normal,
      curve: FinovoDurations.emphasized,
    );
  }

  void _handleQuickAdd(String input) {
    final store = FinovoScope.of(context);
    final parsed = store.parseQuickInput(input);
    FinovoModals.showAddTransaction(
      context,
      initialType: parsed.type,
      initialAmount: parsed.amount,
      initialTitle: parsed.title,
      initialCategoryId: parsed.categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showQuickAdd = _tabIndex == 0 || _tabIndex == 1;

    final pages = [
      _KeepAlivePage(
        child: HomePage(
          onViewAllCategories: () => _goToTab(3),
        ),
      ),
      const _KeepAlivePage(child: HistoryPage()),
      const _KeepAlivePage(child: BudgetPage()),
      const _KeepAlivePage(child: StatisticsPage()),
      const _KeepAlivePage(child: SettingsPage()),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: FinovoSizes.maxContentWidth,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: PageView(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(
                      parent: PageScrollPhysics(),
                    ),
                    onPageChanged: (index) {
                      if (index != _tabIndex) {
                        setState(() => _tabIndex = index);
                      }
                    },
                    children: pages,
                  ),
                ),
                Positioned(
                  left: FinovoSpacing.md,
                  right: FinovoSpacing.md,
                  bottom: FinovoSpacing.md,
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: FinovoDurations.fast,
                          switchInCurve: FinovoDurations.standard,
                          switchOutCurve: FinovoDurations.standard,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.25),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: showQuickAdd
                              ? Padding(
                                  key: const ValueKey('quick-add'),
                                  padding: const EdgeInsets.only(
                                    bottom: FinovoSpacing.sm,
                                  ),
                                  child: FinovoQuickAddBar(
                                    onSubmit: _handleQuickAdd,
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('no-quick-add'),
                                ),
                        ),
                        FinovoBottomNav(
                          currentIndex: _tabIndex,
                          onTap: _goToTab,
                        ),
                      ],
                    ),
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

/// Preserves scroll position and state of each page inside the [PageView].
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(child: widget.child);
  }
}
