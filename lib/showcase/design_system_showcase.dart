import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import 'mock_data.dart';

/// Interactive catalog showcasing Finovo tokens, dark/light themes, and every
/// shared widget using realistic in-memory mock data.
class DesignSystemShowcase extends StatefulWidget {
  const DesignSystemShowcase({super.key});

  @override
  State<DesignSystemShowcase> createState() => _DesignSystemShowcaseState();
}

class _DesignSystemShowcaseState extends State<DesignSystemShowcase> {
  int _navIndex = 0;

  // Interactive demo state (in-memory)
  int? _selectedSlice;
  String _txType = 'Expense';
  String _frequency = 'Monthly';
  bool _notificationsEnabled = true;
  int _selectedCategoryIndex = 0;
  FinovoTransactionFilter _filter = FinovoTransactionFilter.all;
  DateTime? _fromDate;
  DateTime? _toDate;
  double _monthlyBudget = FinovoMockData.monthlyBudget;
  late List<MockTransaction> _transactions;

  @override
  void initState() {
    super.initState();
    _transactions = FinovoMockData.initialTransactions();
  }

  double get _totalSpent => FinovoMockData.spendingCategories.fold(
    0,
    (sum, item) => sum + item.spent,
  );

  void _handleQuickAdd(String raw) {
    final match = RegExp(r'^(\d+(?:\.\d+)?)\s*(.*)$').firstMatch(raw);
    final amount = double.tryParse(match?.group(1) ?? '') ?? 100;
    final rawLabel = match?.group(2)?.trim() ?? '';
    final label = rawLabel.isNotEmpty ? rawLabel : 'Quick Expense';
    final capitalized = label[0].toUpperCase() + label.substring(1);

    setState(() {
      _transactions.insert(
        0,
        MockTransaction(
          id: 't-${DateTime.now().microsecondsSinceEpoch}',
          title: capitalized,
          category: 'Others',
          dateLabel: 'Today',
          amount: amount,
          isIncome: false,
          icon: Icons.bolt_rounded,
          color: FinovoColors.catGroceries,
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added "$capitalized" (${FinovoMockData.formatInr(amount)})',
        ),
      ),
    );
  }

  Future<void> _openAddBudgetSheet() {
    final controller = TextEditingController(
      text: _monthlyBudget.round().toString(),
    );
    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Add Budget',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinovoInputField(
                  label: 'Monthly Limit (₹)',
                  hint: 'Enter amount',
                  controller: controller,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Frequency',
                  style: FinovoTypography.labelM.copyWith(
                    color: ctx.finovoColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                FinovoSegmentedControl<String>(
                  items: const ['Daily', 'Weekly', 'Monthly', 'Yearly'],
                  selected: _frequency,
                  height: FinovoSizes.frequencyPillHeight,
                  labelBuilder: (item) => item,
                  onChanged: (value) {
                    setSheetState(() => _frequency = value);
                    setState(() => _frequency = value);
                  },
                ),
                const SizedBox(height: FinovoSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: FinovoButton(
                        label: 'Cancel',
                        variant: FinovoButtonVariant.secondary,
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                      ),
                    ),
                    const SizedBox(width: FinovoSpacing.sm),
                    Expanded(
                      child: FinovoButton(
                        label: 'Save Budget',
                        onPressed: () {
                          final parsed = double.tryParse(controller.text.trim());
                          if (parsed != null && parsed > 0) {
                            setState(() => _monthlyBudget = parsed);
                          }
                          Navigator.of(sheetCtx).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openCategorySheet() {
    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Choose Category',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: FinovoSpacing.sm,
                    crossAxisSpacing: FinovoSpacing.sm,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: FinovoMockData.pickerCategories.length,
                  itemBuilder: (context, index) {
                    final cat = FinovoMockData.pickerCategories[index];
                    return FinovoCategoryTile(
                      label: cat.name,
                      icon: cat.icon,
                      color: cat.color,
                      isSelected: _selectedCategoryIndex == index,
                      onTap: () {
                        setSheetState(() => _selectedCategoryIndex = index);
                        setState(() => _selectedCategoryIndex = index);
                      },
                    );
                  },
                ),
                const SizedBox(height: FinovoSpacing.md),
                FinovoButton(
                  label: 'Confirm Category',
                  expand: true,
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final themeController = FinovoThemeScope.of(context);

    final pages = [
      _buildTokensTab(colors, themeController),
      _buildTransactionsTab(colors),
      _buildChartsAndBudgetTab(colors),
      _buildControlsTab(colors, themeController),
      _buildModalsAndGridTab(colors),
    ];

    const titles = [
      'Design Tokens',
      'Transactions',
      'Charts & Budget',
      'Controls & Inputs',
      'Modals & Grid',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const FinovoLogo(size: 28),
            const SizedBox(width: FinovoSpacing.xs + 2),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Finovo UI',
                  style: FinovoTypography.heading5.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  titles[_navIndex],
                  style: FinovoTypography.labelS.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: FinovoSpacing.md),
            child: FinovoThemeToggle(
              isDark: themeController.isDark,
              onChanged: themeController.setDark,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: FinovoSizes.maxContentWidth,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    FinovoSpacing.md,
                    FinovoSpacing.sm,
                    FinovoSpacing.md,
                    _navIndex == 1 ? 180 : 112,
                  ),
                  child: pages[_navIndex],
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
                      if (_navIndex == 1) ...[
                        FinovoQuickAddBar(onSubmit: _handleQuickAdd),
                        const SizedBox(height: FinovoSpacing.sm),
                      ],
                      FinovoBottomNav(
                        currentIndex: _navIndex,
                        onTap: (index) => setState(() => _navIndex = index),
                        items: const [
                          FinovoNavItem(
                            label: 'Tokens',
                            icon: Icons.palette_outlined,
                            activeIcon: Icons.palette_rounded,
                          ),
                          FinovoNavItem(
                            label: 'Transactions',
                            icon: Icons.history_rounded,
                          ),
                          FinovoNavItem(
                            label: 'Budget',
                            icon: Icons.account_balance_wallet_outlined,
                            activeIcon: Icons.account_balance_wallet_rounded,
                          ),
                          FinovoNavItem(
                            label: 'Controls',
                            icon: Icons.tune_rounded,
                          ),
                          FinovoNavItem(
                            label: 'Modals',
                            icon: Icons.grid_view_outlined,
                            activeIcon: Icons.grid_view_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTokensTab(
    FinovoColors colors,
    FinovoThemeController themeController,
  ) {
    final colorTokens = <(String, String, Color)>[
      ('Background', _hex(colors.background), colors.background),
      ('Surface', _hex(colors.surface), colors.surface),
      ('Elevated', _hex(colors.elevated), colors.elevated),
      ('Border', _hex(colors.border), colors.border),
      ('Primary Green', _hex(colors.primaryGreen), colors.primaryGreen),
      ('Dark Green', _hex(colors.darkGreen), colors.darkGreen),
      ('Green Soft BG', _hex(colors.greenSoftBg), colors.greenSoftBg),
      ('Red', _hex(colors.red), colors.red),
      ('Red Soft BG', _hex(colors.redSoftBg), colors.redSoftBg),
      ('Text Primary', _hex(colors.textPrimary), colors.textPrimary),
      ('Text Secondary', _hex(colors.textSecondary), colors.textSecondary),
      ('Muted', _hex(colors.muted), colors.muted),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinovoCard(
          ambientGlow: true,
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: FinovoRadii.lgAll,
                  border: Border.all(color: colors.border),
                ),
                alignment: Alignment.center,
                child: const FinovoLogo(size: 36),
              ),
              const SizedBox(width: FinovoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Finovo Design System',
                      style: FinovoTypography.heading5.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      themeController.isDark
                          ? 'Active: Dark Mode (default)'
                          : 'Active: Light Mode',
                      style: FinovoTypography.bodyS.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: FinovoSpacing.lg),
        _SectionHeader(
          title: 'Semantic Colors',
          subtitle: 'Live Figma variables for active theme',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: FinovoSpacing.sm,
            crossAxisSpacing: FinovoSpacing.sm,
            childAspectRatio: 1.08,
          ),
          itemCount: colorTokens.length,
          itemBuilder: (context, index) {
            final (name, hex, color) = colorTokens[index];
            return FinovoCard(
              padding: const EdgeInsets.all(FinovoSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: FinovoRadii.smAll,
                        border: Border.all(color: colors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    style: FinovoTypography.labelS.copyWith(
                      color: colors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    hex,
                    style: FinovoTypography.labelS.copyWith(
                      color: colors.textSecondary,
                      fontSize: 10,
                      fontFeatures: FinovoTypography.tabularFigures,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: FinovoSpacing.lg),
        const _SectionHeader(
          title: 'Typography Scale',
          subtitle: 'Inter · Tabular figures on amounts',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TypeSample(
                token: 'Heading 1 · 48 Bold',
                style: FinovoTypography.heading1.copyWith(
                  color: colors.textPrimary,
                ),
                sample: '₹2,150',
              ),
              const Divider(height: FinovoSpacing.lg),
              _TypeSample(
                token: 'Heading 2 · 32 SemiBold',
                style: FinovoTypography.heading2.copyWith(
                  color: colors.primaryGreen,
                ),
                sample: '₹2,545',
              ),
              const Divider(height: FinovoSpacing.lg),
              _TypeSample(
                token: 'Heading 4 · 18 Medium',
                style: FinovoTypography.heading4.copyWith(
                  color: colors.textPrimary,
                ),
                sample: 'Spending by Category',
              ),
              const Divider(height: FinovoSpacing.lg),
              _TypeSample(
                token: 'Body M · 16 Regular',
                style: FinovoTypography.bodyM.copyWith(
                  color: colors.textPrimary,
                ),
                sample: 'Track daily income and expenses smoothly.',
              ),
              const Divider(height: FinovoSpacing.lg),
              _TypeSample(
                token: 'Body S · 14 Regular',
                style: FinovoTypography.bodyS.copyWith(
                  color: colors.textSecondary,
                ),
                sample: '₹2,850 spent of ₹5,000 monthly budget',
              ),
              const Divider(height: FinovoSpacing.lg),
              _TypeSample(
                token: 'Label M · 14 Medium',
                style: FinovoTypography.labelM.copyWith(
                  color: colors.textPrimary,
                ),
                sample: 'Utilities · Monthly · Apr 2026',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsTab(FinovoColors colors) {
    final filtered = _transactions.where((tx) {
      return switch (_filter) {
        FinovoTransactionFilter.all => true,
        FinovoTransactionFilter.income => tx.isIncome,
        FinovoTransactionFilter.expense => !tx.isIncome,
      };
    }).toList();

    final netTotal = filtered.fold<double>(
      0,
      (sum, tx) => sum + (tx.isIncome ? tx.amount : -tx.amount),
    );
    final isNeg = netTotal < 0;
    final netLabel =
        '${isNeg ? '-' : '+'}${FinovoMockData.formatInr(netTotal.abs(), decimals: true)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(
          title: 'Filter Bar & History Group',
          subtitle: 'Try filtering or adding via the quick-add pill below',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoFilterBar(
          selectedFilter: _filter,
          fromDate: _fromDate,
          toDate: _toDate,
          onFilterChanged: (next) => setState(() => _filter = next),
          onDateRangeChanged: (from, to) {
            setState(() {
              _fromDate = from;
              _toDate = to;
            });
          },
        ),
        const SizedBox(height: FinovoSpacing.md),
        if (filtered.isEmpty)
          FinovoCard(
            child: Center(
              child: Text(
                'No matching transactions.',
                style: FinovoTypography.bodyS.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          )
        else
          FinovoTransactionGroup(
            monthLabel: 'April 2026',
            totalLabel: netLabel,
            isNegativeTotal: isNeg,
            children: [
              for (final tx in filtered)
                FinovoTransactionTile(
                  title: tx.title,
                  dateLabel: tx.dateLabel,
                  amountText: FinovoMockData.formatInr(
                    tx.amount,
                    decimals: true,
                  ),
                  isIncome: tx.isIncome,
                  icon: tx.icon,
                  categoryColor: tx.color,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${tx.title} · ${tx.category}'),
                      ),
                    );
                  },
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildChartsAndBudgetTab(FinovoColors colors) {
    final totalSpent = _totalSpent;
    final remaining = _monthlyBudget - totalSpent;
    final progress = _monthlyBudget > 0 ? totalSpent / _monthlyBudget : 0.0;

    final segments = [
      for (final cat in FinovoMockData.spendingCategories)
        FinovoDonutSegment(
          label: cat.name,
          value: cat.spent,
          color: cat.color,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              FinovoMockData.formatInr(remaining),
              style: FinovoTypography.heading1.copyWith(
                color: remaining < 0 ? colors.red : colors.textPrimary,
              ),
            ),
            const SizedBox(height: FinovoSpacing.xxs + 2),
            Text(
              '${FinovoMockData.formatInr(totalSpent)} spent of ${FinovoMockData.formatInr(_monthlyBudget)}',
              style: FinovoTypography.bodyS.copyWith(
                color: colors.textSecondary,
                fontFeatures: FinovoTypography.tabularFigures,
              ),
            ),
          ],
        ),
        const SizedBox(height: FinovoSpacing.lg),
        FinovoDonutChartCard(
          title: 'Spending by Category',
          segments: segments,
          selectedIndex: _selectedSlice,
          onSegmentSelected: (idx) => setState(() => _selectedSlice = idx),
          onActionTap: () => setState(() => _selectedSlice = null),
        ),
        const SizedBox(height: FinovoSpacing.md),
        FinovoCard(
          padding: const EdgeInsets.all(FinovoSpacing.sm),
          child: Column(
            children: [
              for (var i = 0; i < FinovoMockData.spendingCategories.length; i++)
                Builder(
                  builder: (context) {
                    final cat = FinovoMockData.spendingCategories[i];
                    final pct =
                        totalSpent > 0 ? (cat.spent / totalSpent * 100).round() : 0;
                    return FinovoCategoryRow(
                      label: cat.name,
                      icon: cat.icon,
                      color: cat.color,
                      amountText: FinovoMockData.formatInr(cat.spent),
                      percentText: '$pct%',
                      isHighlighted: _selectedSlice == i,
                      onTap: () {
                        setState(() {
                          _selectedSlice = _selectedSlice == i ? null : i;
                        });
                      },
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: FinovoSpacing.md),
        FinovoBudgetSummaryCard(
          title: 'Monthly Budget',
          spentText: FinovoMockData.formatInr(totalSpent),
          limitText: FinovoMockData.formatInr(_monthlyBudget),
          progress: progress,
          onEdit: _openAddBudgetSheet,
        ),
      ],
    );
  }

  Widget _buildControlsTab(
    FinovoColors colors,
    FinovoThemeController themeController,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(
          title: 'Buttons',
          subtitle: 'Primary, secondary, outline, and danger variants (44px)',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinovoButton(
                label: 'Add Transaction',
                icon: Icons.add_rounded,
                expand: true,
                onPressed: _openAddBudgetSheet,
              ),
              const SizedBox(height: FinovoSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FinovoButton(
                      label: 'Secondary',
                      variant: FinovoButtonVariant.secondary,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: FinovoSpacing.sm),
                  Expanded(
                    child: FinovoButton(
                      label: 'Outline',
                      variant: FinovoButtonVariant.outline,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FinovoSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FinovoButton(
                      label: 'Delete',
                      icon: Icons.delete_outline_rounded,
                      variant: FinovoButtonVariant.danger,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: FinovoSpacing.sm),
                  Expanded(
                    child: FinovoButton(
                      label: 'Danger Soft',
                      variant: FinovoButtonVariant.dangerSoft,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: FinovoSpacing.lg),
        const _SectionHeader(
          title: 'Segmented Controls',
          subtitle: 'Transaction type & recurring frequency pills',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinovoSegmentedControl<String>(
                items: const ['Expense', 'Income'],
                selected: _txType,
                labelBuilder: (item) => item,
                activeColorBuilder: (item, c) =>
                    item == 'Income' ? c.primaryGreen : c.textPrimary,
                onChanged: (v) => setState(() => _txType = v),
              ),
              const SizedBox(height: FinovoSpacing.md),
              FinovoSegmentedControl<String>(
                items: const ['Daily', 'Weekly', 'Monthly', 'Yearly'],
                selected: _frequency,
                height: FinovoSizes.frequencyPillHeight,
                labelBuilder: (item) => item,
                onChanged: (v) => setState(() => _frequency = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: FinovoSpacing.lg),
        const _SectionHeader(
          title: 'Inputs & Toggles',
          subtitle: 'Labeled 42px fields and settings switches',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoCard(
          child: Column(
            children: [
              const FinovoInputField(
                label: 'Amount',
                hint: 'Enter amount',
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: FinovoSpacing.md),
              const FinovoInputField(
                label: 'Date',
                hint: 'Choose Date',
                readOnly: true,
                suffixIcon: Icons.calendar_today_outlined,
              ),
              const SizedBox(height: FinovoSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Dark Mode',
                      style: FinovoTypography.bodyM.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  FinovoThemeToggle(
                    isDark: themeController.isDark,
                    onChanged: themeController.setDark,
                  ),
                ],
              ),
              const Divider(height: FinovoSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daily Reminders',
                      style: FinovoTypography.bodyM.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  FinovoSwitch(
                    value: _notificationsEnabled,
                    onChanged: (v) =>
                        setState(() => _notificationsEnabled = v),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModalsAndGridTab(FinovoColors colors) {
    final selectedCat = FinovoMockData.pickerCategories[_selectedCategoryIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'Category Grid',
          subtitle: 'Selected: ${selectedCat.name}',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoCard(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: FinovoSpacing.sm,
              crossAxisSpacing: FinovoSpacing.sm,
              childAspectRatio: 1.0,
            ),
            itemCount: FinovoMockData.pickerCategories.length,
            itemBuilder: (context, index) {
              final cat = FinovoMockData.pickerCategories[index];
              return FinovoCategoryTile(
                label: cat.name,
                icon: cat.icon,
                color: cat.color,
                isSelected: _selectedCategoryIndex == index,
                onTap: () => setState(() => _selectedCategoryIndex = index),
              );
            },
          ),
        ),
        const SizedBox(height: FinovoSpacing.lg),
        const _SectionHeader(
          title: 'Modal Bottom Sheets',
          subtitle: 'Shared FinovoBottomSheet shell with 48×4 drag handle',
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoButton(
          label: 'Open Add Budget Modal',
          icon: Icons.account_balance_wallet_outlined,
          expand: true,
          onPressed: _openAddBudgetSheet,
        ),
        const SizedBox(height: FinovoSpacing.sm),
        FinovoButton(
          label: 'Open Category Picker Modal',
          icon: Icons.category_outlined,
          variant: FinovoButtonVariant.secondary,
          expand: true,
          onPressed: _openCategorySheet,
        ),
      ],
    );
  }

  String _hex(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: FinovoTypography.heading4.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: FinovoTypography.bodyS.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TypeSample extends StatelessWidget {
  const _TypeSample({
    required this.token,
    required this.style,
    required this.sample,
  });

  final String token;
  final TextStyle style;
  final String sample;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          token,
          style: FinovoTypography.labelS.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 4),
        Text(sample, style: style),
      ],
    );
  }
}
