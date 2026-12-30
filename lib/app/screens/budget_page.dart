import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';
import '../state/finovo_store.dart';
import '../widgets/finovo_modals.dart';

/// 3. Budget Management — matches Figma Version 1 `Budget Management`.
class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final store = FinovoScope.of(context);
    final spent = store.totalSpentCurrentMonth;
    final limit = store.monthlyBudget;
    final budgeted = store.categories
        .where((c) => c.budgetLimit != null && c.budgetLimit! > 0)
        .toList();
    final unbudgeted = store.categories
        .where((c) => c.budgetLimit == null || c.budgetLimit! <= 0)
        .toList();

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
            'Budget Management',
            style: FinovoTypography.heading3.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: FinovoSpacing.md),
          FinovoBudgetSummaryCard(
            title: 'Monthly Budget',
            spentText: store.formatAmount(spent),
            limitText: store.formatAmount(limit),
            progress: limit > 0 ? spent / limit : 0,
            onEdit: () => FinovoModals.showMonthlyBudgetModal(context),
          ),
          const SizedBox(height: FinovoSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Category Budgets',
                  style: FinovoTypography.heading4.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              FinovoButton(
                label: 'Set Budget',
                height: 36,
                onPressed: () => FinovoModals.showSetCategoryBudget(context),
              ),
            ],
          ),
          const SizedBox(height: FinovoSpacing.sm),

          // Budgeted Category Cards
          for (final cat in budgeted) ...[
            _BudgetCategoryCard(
              category: cat,
              spent: store.spentForCategory(cat.id),
              onEdit: () => FinovoModals.showSetCategoryBudget(
                context,
                initialCategory: cat,
              ),
            ),
            const SizedBox(height: FinovoSpacing.sm),
          ],

          // Unbudgeted Category Cards
          for (final cat in unbudgeted) ...[
            _UnbudgetedCategoryCard(
              category: cat,
              onSetBudget: () => FinovoModals.showSetCategoryBudget(
                context,
                initialCategory: cat,
              ),
            ),
            const SizedBox(height: FinovoSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _BudgetCategoryCard extends StatelessWidget {
  const _BudgetCategoryCard({
    required this.category,
    required this.spent,
    required this.onEdit,
  });

  final CategoryModel category;
  final double spent;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final store = FinovoScope.of(context);
    final limit = category.budgetLimit ?? 0;
    final remaining = limit - spent;
    final ratio = limit > 0 ? spent / limit : 0.0;
    final percent = (ratio * 100).round();
    final isOver = remaining < 0;

    return FinovoCard(
      child: Column(
        children: [
          Row(
            children: [
              FinovoCategoryBadge(
                icon: category.icon,
                color: category.color,
                size: 48,
                softBackground: true,
              ),
              const SizedBox(width: FinovoSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: FinovoTypography.heading5.copyWith(
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${store.formatAmount(spent)} / ${store.formatAmount(limit)}',
                      style: FinovoTypography.bodyS.copyWith(
                        color: colors.textSecondary,
                        fontFeatures: FinovoTypography.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: 'Edit budget',
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: FinovoSpacing.sm),
          FinovoBudgetProgressBar(
            progress: ratio,
            height: 6,
            color: category.color,
          ),
          const SizedBox(height: FinovoSpacing.xs + 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  isOver
                      ? '${store.formatAmount(remaining.abs())} over budget'
                      : '${store.formatAmount(remaining)} remaining',
                  style: FinovoTypography.labelS.copyWith(
                    color: isOver ? colors.red : colors.textSecondary,
                    fontFeatures: FinovoTypography.tabularFigures,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: FinovoTypography.labelS.copyWith(
                  color: isOver ? colors.red : colors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontFeatures: FinovoTypography.tabularFigures,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnbudgetedCategoryCard extends StatelessWidget {
  const _UnbudgetedCategoryCard({
    required this.category,
    required this.onSetBudget,
  });

  final CategoryModel category;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;

    return FinovoCard(
      padding: const EdgeInsets.all(FinovoSpacing.md),
      child: Row(
        children: [
          FinovoCategoryBadge(
            icon: category.icon,
            color: category.color,
            size: 44,
            softBackground: true,
          ),
          const SizedBox(width: FinovoSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: FinovoTypography.bodyM.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Budget not set',
                  style: FinovoTypography.labelS.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: colors.greenSoftBg,
            borderRadius: FinovoRadii.pillAll,
            child: InkWell(
              onTap: onSetBudget,
              borderRadius: FinovoRadii.pillAll,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinovoSpacing.sm,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: FinovoRadii.pillAll,
                  border: Border.all(
                    color: colors.primaryGreen.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  'Set Budget',
                  style: FinovoTypography.labelS.copyWith(
                    color: colors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
