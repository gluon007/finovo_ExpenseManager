import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finovo_v_1/app/state/finovo_store.dart';
import 'package:finovo_v_1/design_system/design_system.dart';
import 'package:finovo_v_1/main.dart';

void main() {
  testWidgets('Homepage renders exact Figma budget totals', (tester) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    expect(find.text('Remaining Budget'), findsOneWidget);
    expect(find.text('₹2150'), findsOneWidget);
    expect(find.text('₹2850 spent of ₹5000'), findsOneWidget);
    expect(find.text('Spending by Category'), findsOneWidget);
  });

  testWidgets('All 5 pages navigate cleanly and stay interactive', (
    tester,
  ) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    // 2. History
    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
    expect(find.text('April 2026'), findsOneWidget);
    expect(find.text('March 2026'), findsOneWidget);

    // Filter to Income only
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Salary'), findsOneWidget);
    expect(find.text('Weekly groceries'), findsNothing);

    // 3. Budget Management
    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Budget Management'), findsOneWidget);
    expect(find.text('Category Budgets'), findsOneWidget);

    // 4. Statistics
    await tester.tap(find.byIcon(Icons.trending_up_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Category Distribution'), findsOneWidget);
    expect(find.text('Spending Trend'), findsOneWidget);
    expect(find.text('Category Comparison'), findsOneWidget);

    // 5. Settings + Dark/Light toggle
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);

    final toggle = find.byType(FinovoThemeToggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
  });

  testWidgets('Quick-add opens prefilled modal and saves on Save tap', (
    tester,
  ) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Add Transaction'), findsNothing);
    expect(find.text('₹2150'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(FinovoQuickAddBar).first,
        matching: find.byType(TextField),
      ),
      '150 coffee',
    );
    await tester.tap(find.byIcon(Icons.send_rounded).first);
    await tester.pumpAndSettle();

    // Opens modal without mutating totals yet
    expect(find.text('Add Transaction'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('₹2150'), findsOneWidget);

    // Tap Save to commit transaction
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // 2150 - 150 = 2000 remaining; 2850 + 150 = 3000 spent
    expect(find.text('₹2000'), findsOneWidget);
    expect(find.text('₹3000 spent of ₹5000'), findsOneWidget);
  });

  testWidgets('Swiping slides between pages and updates active nav index', (
    tester,
  ) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    // Start on Homepage (index 0)
    expect(
      tester.widget<FinovoBottomNav>(find.byType(FinovoBottomNav)).currentIndex,
      0,
    );

    // Swipe left -> History (index 1)
    await tester.fling(find.byType(PageView), const Offset(-350, 0), 1000);
    await tester.pumpAndSettle();

    expect(
      tester.widget<FinovoBottomNav>(find.byType(FinovoBottomNav)).currentIndex,
      1,
    );
    expect(find.text('History'), findsOneWidget);

    // Swipe left again -> Budget Management (index 2)
    await tester.fling(find.byType(PageView), const Offset(-350, 0), 1000);
    await tester.pumpAndSettle();

    expect(
      tester.widget<FinovoBottomNav>(find.byType(FinovoBottomNav)).currentIndex,
      2,
    );
    expect(find.text('Budget Management'), findsOneWidget);

    // Swipe right -> back to History (index 1)
    await tester.fling(find.byType(PageView), const Offset(350, 0), 1000);
    await tester.pumpAndSettle();

    expect(
      tester.widget<FinovoBottomNav>(find.byType(FinovoBottomNav)).currentIndex,
      1,
    );
  });

  testWidgets('Modal expands to full screen on slide up and shrinks on slide down', (
    tester,
  ) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    // Open Add Transaction modal from Quick-Add
    await tester.enterText(
      find.descendant(
        of: find.byType(FinovoQuickAddBar).first,
        matching: find.byType(TextField),
      ),
      '200 lunch',
    );
    await tester.tap(find.byIcon(Icons.send_rounded).first);
    await tester.pumpAndSettle();

    final sheetFinder = find.byType(FinovoBottomSheet);
    final closeButton = find.byTooltip('Close');
    expect(sheetFinder, findsOneWidget);
    expect(closeButton, findsOneWidget);

    final screenHeight = tester.getSize(find.byType(MaterialApp)).height;
    final halfHeight = tester.getSize(sheetFinder).height;
    expect(halfHeight, lessThan(screenHeight * 0.7));

    // Slide up over the modal header -> expands to full screen
    await tester.drag(find.text('Add Transaction'), const Offset(0, -400));
    await tester.pumpAndSettle();

    final fullHeight = tester.getSize(sheetFinder).height;
    expect(fullHeight, closeTo(screenHeight, 2.0));
    expect(closeButton, findsOneWidget);

    // Slide down over the modal header -> returns to half screen
    await tester.drag(find.text('Add Transaction'), const Offset(0, 320));
    await tester.pumpAndSettle();

    final restoredHeight = tester.getSize(sheetFinder).height;
    expect(restoredHeight, lessThan(screenHeight * 0.7));
    expect(sheetFinder, findsOneWidget);

    // Close via X button
    await tester.tap(closeButton);
    await tester.pumpAndSettle();
    expect(sheetFinder, findsNothing);
  });

  testWidgets('Deleting a category in Settings removes it immediately', (
    tester,
  ) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    final deleteButtons = find.byTooltip('Delete category');
    expect(deleteButtons, findsWidgets);

    await tester.ensureVisible(deleteButtons.first);
    await tester.tap(deleteButtons.first);
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsNothing);
  });

  test('Clean release store starts with zero mock transactions and budgets', () {
    final cleanStore = FinovoStore(seedDemoData: false);

    expect(cleanStore.monthlyBudget, 0);
    expect(cleanStore.totalSpentCurrentMonth, 0);
    expect(cleanStore.remainingBudget, 0);
    expect(cleanStore.transactions, isEmpty);
    expect(cleanStore.recurring, isEmpty);
    expect(cleanStore.categories.every((c) => c.budgetLimit == null), isTrue);

    // Deleting a category also works cleanly in fresh state
    final firstId = cleanStore.categories.first.id;
    final initialCount = cleanStore.categories.length;
    cleanStore.deleteCategory(firstId);
    expect(cleanStore.categories.length, initialCount - 1);
  });

  testWidgets('Settings App Icon selector renders and switches all 4 styles', (
    tester,
  ) async {
    await tester.pumpWidget(const FinovoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('App Icon'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark Mono'), findsOneWidget);
    expect(find.text('Light Mono'), findsOneWidget);

    await tester.tap(find.text('Light Mono'));
    await tester.pumpAndSettle();

    expect(
      find.text('App icon changed to "Light Mono"'),
      findsOneWidget,
    );
  });
}
