import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../state/finovo_store.dart';

/// 1. Homepage / Dashboard — matches Figma Version 1 `Dashboard`.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onViewAllCategories});

  final VoidCallback onViewAllCategories;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final store = FinovoScope.of(context);
    final breakdown = store.spendingBreakdown();
    final remaining = store.remainingBudget;
    final spent = store.totalSpentCurrentMonth;

    final segments = [
      for (final (cat, amount, _) in breakdown)
        FinovoDonutSegment(label: cat.name, value: amount, color: cat.color),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        FinovoSpacing.md,
        FinovoSpacing.lg,
        FinovoSpacing.md,
        180,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Centered Hero Budget Summary
          Column(
            children: [
              Text(
                'Remaining Budget',
                style: FinovoTypography.labelM.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: FinovoSpacing.xs),
              Text(
                '${remaining < 0 ? '-' : ''}${store.formatAmount(remaining)}',
                style: FinovoTypography.heading1.copyWith(
                  color: remaining < 0 ? colors.red : colors.textPrimary,
                ),
              ),
              const SizedBox(height: FinovoSpacing.xs),
              Text(
                '${store.formatAmount(spent)} spent of ${store.formatAmount(store.monthlyBudget)}',
                style: FinovoTypography.bodyS.copyWith(
                  color: colors.textSecondary,
                  fontFeatures: FinovoTypography.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // Animated Donut Card
          FinovoDonutChartCard(
            title: 'Spending by Category',
            currencySymbol: store.currency.symbol,
            segments: segments,
            selectedIndex: _selectedIndex,
            onSegmentSelected: (idx) => setState(() => _selectedIndex = idx),
            onActionTap: widget.onViewAllCategories,
          ),
          const SizedBox(height: FinovoSpacing.md),

          // Category Breakdown Rows
          for (var i = 0; i < breakdown.length; i++) ...[
            Builder(
              builder: (context) {
                final (cat, amount, pct) = breakdown[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: FinovoSpacing.xs),
                  child: FinovoCategoryRow(
                    label: cat.name,
                    icon: cat.icon,
                    color: cat.color,
                    amountText: store.formatAmount(amount),
                    percentText: '$pct%',
                    isHighlighted: _selectedIndex == i,
                    onTap: () => setState(
                      () => _selectedIndex = _selectedIndex == i ? null : i,
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
