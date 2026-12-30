import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';
import '../state/finovo_store.dart';
import '../widgets/finovo_charts.dart';

/// 4. Statistics — matches Figma Version 1 Statistics screen.
class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  int? _selectedSlice;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final store = FinovoScope.of(context);
    final period = store.statsPeriod;
    final breakdown = store.spendingBreakdown(period: period);
    final trendPoints = store.trendData(period);

    final segments = [
      for (final (cat, amount, _) in breakdown)
        FinovoDonutSegment(label: cat.name, value: amount, color: cat.color),
    ];

    final topBars = [
      for (final (cat, amount, _) in breakdown.take(6))
        (cat.name, amount, cat.color),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        FinovoSpacing.md,
        FinovoSpacing.md,
        FinovoSpacing.md,
        120,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Statistics',
            style: FinovoTypography.heading3.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: FinovoSpacing.md),

          // Week / Month / Year pills
          FinovoSegmentedControl<StatsPeriod>(
            items: StatsPeriod.values,
            selected: period,
            height: 36,
            activeColorBuilder: (_, c) => c.primaryGreen,
            labelBuilder: (p) => switch (p) {
              StatsPeriod.week => 'Week',
              StatsPeriod.month => 'Month',
              StatsPeriod.year => 'Year',
            },
            onChanged: (next) {
              setState(() => _selectedSlice = null);
              store.setStatsPeriod(next);
            },
          ),
          const SizedBox(height: FinovoSpacing.md),

          // Category Distribution Donut Card
          FinovoDonutChartCard(
            title: 'Category Distribution',
            actionLabel: null,
            currencySymbol: store.currency.symbol,
            segments: segments,
            selectedIndex: _selectedSlice,
            onSegmentSelected: (idx) => setState(() => _selectedSlice = idx),
          ),
          const SizedBox(height: FinovoSpacing.sm),

          // Category breakdown list
          FinovoCard(
            padding: const EdgeInsets.all(FinovoSpacing.sm),
            child: Column(
              children: [
                for (var i = 0; i < breakdown.length; i++)
                  Builder(
                    builder: (context) {
                      final (cat, amount, pct) = breakdown[i];
                      return FinovoCategoryRow(
                        label: cat.name,
                        icon: cat.icon,
                        color: cat.color,
                        amountText: store.formatAmount(amount),
                        percentText: '$pct%',
                        isHighlighted: _selectedSlice == i,
                        onTap: () => setState(
                          () => _selectedSlice = _selectedSlice == i ? null : i,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.md),

          // Spending Trend Dual Line Chart
          FinovoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spending Trend',
                  style: FinovoTypography.heading5.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.md),
                FinovoTrendLineChart(
                  points: trendPoints,
                  currencySymbol: store.currency.symbol,
                ),
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.md),

          // Category Comparison Bar Chart
          FinovoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category Comparison',
                  style: FinovoTypography.heading5.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.md),
                FinovoComparisonBarChart(items: topBars),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
