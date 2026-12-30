import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';
import '../services/app_icon_service.dart';
import '../state/finovo_store.dart';
import '../widgets/finovo_modals.dart';

/// 5. Settings — matches Figma Version 1 `Settings`.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final store = FinovoScope.of(context);
    final themeController = FinovoThemeScope.of(context);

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
            'Settings',
            style: FinovoTypography.heading3.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // Theme
          const _SettingsSectionTitle(
            icon: Icons.dark_mode_rounded,
            title: 'Theme',
          ),
          const SizedBox(height: FinovoSpacing.xs),
          FinovoCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Dark Mode',
                    style: FinovoTypography.bodyM.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                FinovoThemeToggle(
                  isDark: themeController.isDark,
                  onChanged: themeController.setDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // App Icon
          const _SettingsSectionTitle(
            icon: Icons.apps_rounded,
            title: 'App Icon',
          ),
          const SizedBox(height: FinovoSpacing.xs),
          FinovoCard(
            padding: const EdgeInsets.all(FinovoSpacing.sm),
            child: Row(
              children: [
                for (var i = 0; i < FinovoAppIcon.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: FinovoSpacing.xs),
                  Expanded(
                    child: _AppIconOption(
                      option: FinovoAppIcon.values[i],
                      isSelected: store.appIcon == FinovoAppIcon.values[i],
                      onTap: () {
                        final chosen = FinovoAppIcon.values[i];
                        store.setAppIcon(chosen);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'App icon changed to "${chosen.label}"',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // Currency
          const _SettingsSectionTitle(
            icon: Icons.payments_outlined,
            title: 'Currency',
          ),
          const SizedBox(height: FinovoSpacing.xs),
          FinovoCard(
            onTap: () => FinovoModals.showCurrencyPicker(context),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.currency.name,
                        style: FinovoTypography.bodyM.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        store.currency.displayCode,
                        style: FinovoTypography.bodyS.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // Categories
          Row(
            children: [
              const Expanded(
                child: _SettingsSectionTitle(
                  icon: Icons.grid_view_outlined,
                  title: 'Categories',
                ),
              ),
              Material(
                color: colors.greenSoftBg,
                borderRadius: FinovoRadii.mdAll,
                child: InkWell(
                  onTap: () => FinovoModals.showAddOrEditCategory(context),
                  borderRadius: FinovoRadii.mdAll,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(
                      horizontal: FinovoSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: FinovoRadii.mdAll,
                      border: Border.all(
                        color: colors.primaryGreen.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: colors.primaryGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Add',
                          style: FinovoTypography.labelM.copyWith(
                            color: colors.primaryGreen,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FinovoSpacing.xs),
          FinovoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < store.categories.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colors.border),
                  _CategorySettingsRow(
                    category: store.categories[i],
                    onEdit: () => FinovoModals.showAddOrEditCategory(
                      context,
                      existing: store.categories[i],
                    ),
                    onDelete: store.categories.length > 1
                        ? () {
                            final name = store.categories[i].name;
                            store.deleteCategory(store.categories[i].id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Deleted "$name"'),
                              ),
                            );
                          }
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // Recurring Transactions
          const _SettingsSectionTitle(
            icon: Icons.repeat_rounded,
            title: 'Recurring Transactions',
          ),
          const SizedBox(height: FinovoSpacing.xs),
          if (store.recurring.isEmpty)
            FinovoCard(
              padding: const EdgeInsets.symmetric(
                horizontal: FinovoSpacing.md,
                vertical: FinovoSpacing.lg,
              ),
              child: Column(
                children: [
                  Text(
                    'No recurring transactions',
                    style: FinovoTypography.bodyM.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Set up automatic monthly expenses',
                    style: FinovoTypography.bodyS.copyWith(
                      color: colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: FinovoSpacing.md),
                  FinovoButton(
                    label: 'Add Recurring Transaction',
                    expand: true,
                    onPressed: () => FinovoModals.showAddRecurring(context),
                  ),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinovoCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < store.recurring.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: colors.border),
                        Builder(
                          builder: (ctx) {
                            final item = store.recurring[i];
                            final cat = store.categoryById(item.categoryId);
                            final freq = switch (item.frequency) {
                              RecurringFrequency.daily => 'Daily',
                              RecurringFrequency.weekly => 'Weekly',
                              RecurringFrequency.monthly => 'Monthly',
                              RecurringFrequency.yearly => 'Yearly',
                            };
                            return ListTile(
                              leading: FinovoCategoryBadge(
                                icon: cat.icon,
                                color: cat.color,
                                size: FinovoSizes.iconBoxMd,
                                softBackground: true,
                              ),
                              title: Text(
                                item.title,
                                style: FinovoTypography.bodyM.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                '$freq · ${store.formatAmount(item.amount)}',
                                style: FinovoTypography.labelS.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              trailing: IconButton(
                                onPressed: () =>
                                    store.deleteRecurringTransaction(item.id),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colors.red,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                FinovoButton(
                  label: 'Add Recurring Transaction',
                  variant: FinovoButtonVariant.secondary,
                  expand: true,
                  onPressed: () => FinovoModals.showAddRecurring(context),
                ),
              ],
            ),
          const SizedBox(height: FinovoSpacing.lg),

          // Reminders
          const _SettingsSectionTitle(
            icon: Icons.notifications_none_rounded,
            title: 'Reminders',
          ),
          const SizedBox(height: FinovoSpacing.xs),
          FinovoCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Daily Reminder',
                    style: FinovoTypography.bodyM.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                FinovoSwitch(
                  value: store.dailyReminder,
                  onChanged: store.setDailyReminder,
                ),
              ],
            ),
          ),
          const SizedBox(height: FinovoSpacing.lg),

          // Export Reports
          const _SettingsSectionTitle(
            icon: Icons.download_outlined,
            title: 'Export Reports',
          ),
          const SizedBox(height: FinovoSpacing.xs),
          for (final month in const [
            'April 2026',
            'March 2026',
            'February 2026',
          ]) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: FinovoSpacing.xs),
              child: FinovoCard(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Prepared CSV report for $month'),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            month,
                            style: FinovoTypography.bodyM.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Monthly report',
                            style: FinovoTypography.labelS.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.download_rounded,
                      size: 20,
                      color: colors.primaryGreen,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppIconOption extends StatelessWidget {
  const _AppIconOption({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final FinovoAppIcon option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: FinovoDurations.fast,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: FinovoRadii.lgAll,
                  border: Border.all(
                    color: isSelected ? colors.primaryGreen : colors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: FinovoRadii.mdAll,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.asset(
                      option.assetPath,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: colors.primaryGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.surface, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check_rounded,
                      size: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            option.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FinovoTypography.labelS.copyWith(
              color: isSelected ? colors.primaryGreen : colors.textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return Row(
      children: [
        Icon(icon, size: 20, color: colors.textSecondary),
        const SizedBox(width: FinovoSpacing.sm),
        Text(
          title,
          style: FinovoTypography.heading4.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CategorySettingsRow extends StatelessWidget {
  const _CategorySettingsRow({
    required this.category,
    required this.onEdit,
    this.onDelete,
  });

  final CategoryModel category;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FinovoSpacing.md,
        vertical: FinovoSpacing.sm + 2,
      ),
      child: Row(
        children: [
          FinovoCategoryBadge(
            icon: category.icon,
            color: category.color,
            size: FinovoSizes.iconBoxMd,
            softBackground: true,
          ),
          const SizedBox(width: FinovoSpacing.sm),
          Expanded(
            child: Text(
              category.name,
              style: FinovoTypography.bodyM.copyWith(
                color: colors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit category',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: colors.textSecondary,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete category',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
