import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';
import '../state/finovo_store.dart';

/// Collection of interactive bottom-sheet modals matching Finovo Version 1.
abstract final class FinovoModals {
  static Future<void> showAddTransaction(
    BuildContext context, {
    TransactionType initialType = TransactionType.expense,
    double? initialAmount,
    String? initialTitle,
    String? initialCategoryId,
  }) {
    final store = FinovoScope.of(context);
    final amountCtrl = TextEditingController(
      text: initialAmount != null
          ? (initialAmount % 1 == 0
                ? initialAmount.toStringAsFixed(0)
                : initialAmount.toStringAsFixed(2))
          : '',
    );
    final titleCtrl = TextEditingController(text: initialTitle ?? '');
    var type = initialType;
    var selectedCategoryId =
        initialCategoryId != null &&
                store.categories.any((c) => c.id == initialCategoryId)
            ? initialCategoryId
            : store.categories.first.id;
    var selectedDate = DateTime(FinovoStore.currentYear, FinovoStore.currentMonth, 26);

    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Add Transaction',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final colors = ctx.finovoColors;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinovoInputField(
                  label: 'Amount (${store.currency.symbol})',
                  hint: 'Enter amount',
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.sm),
                FinovoInputField(
                  label: 'Title',
                  hint: 'e.g., Weekly groceries',
                  controller: titleCtrl,
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Type',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                FinovoSegmentedControl<TransactionType>(
                  items: const [TransactionType.expense, TransactionType.income],
                  selected: type,
                  labelBuilder: (t) =>
                      t == TransactionType.expense ? 'Expense' : 'Income',
                  activeColorBuilder: (t, c) =>
                      t == TransactionType.income ? c.primaryGreen : c.textPrimary,
                  onChanged: (next) => setSheetState(() => type = next),
                ),
                const SizedBox(height: FinovoSpacing.md),
                FinovoInputField(
                  label: 'Date',
                  hint: store.formatDateShort(selectedDate),
                  readOnly: true,
                  suffixIcon: Icons.calendar_today_outlined,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime(2022),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setSheetState(() => selectedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Category',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                _CategoryGrid(
                  categories: store.categories,
                  selectedId: selectedCategoryId,
                  onSelect: (id) => setSheetState(() => selectedCategoryId = id),
                ),
                const SizedBox(height: FinovoSpacing.lg),
                FinovoButton(
                  label: 'Save',
                  expand: true,
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (amount <= 0) return;
                    store.addTransaction(
                      title: titleCtrl.text,
                      amount: amount,
                      type: type,
                      categoryId: selectedCategoryId,
                      date: selectedDate,
                    );
                    Navigator.of(sheetCtx).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<void> showTransactionDetails(
    BuildContext context,
    TransactionModel transaction,
  ) {
    final store = FinovoScope.of(context);
    final amountCtrl = TextEditingController(
      text: transaction.amount.toStringAsFixed(2),
    );
    final titleCtrl = TextEditingController(text: transaction.title);
    var type = transaction.type;
    var selectedCategoryId = transaction.categoryId;

    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Transaction Details',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final colors = ctx.finovoColors;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinovoInputField(
                  label: 'Title',
                  hint: 'Transaction title',
                  controller: titleCtrl,
                ),
                const SizedBox(height: FinovoSpacing.sm),
                FinovoInputField(
                  label: 'Amount (${store.currency.symbol})',
                  hint: 'Enter amount',
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Type',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                FinovoSegmentedControl<TransactionType>(
                  items: const [TransactionType.expense, TransactionType.income],
                  selected: type,
                  labelBuilder: (t) =>
                      t == TransactionType.expense ? 'Expense' : 'Income',
                  activeColorBuilder: (t, c) =>
                      t == TransactionType.income ? c.primaryGreen : c.textPrimary,
                  onChanged: (next) => setSheetState(() => type = next),
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Category',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                _CategoryGrid(
                  categories: store.categories,
                  selectedId: selectedCategoryId,
                  onSelect: (id) => setSheetState(() => selectedCategoryId = id),
                ),
                const SizedBox(height: FinovoSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: FinovoButton(
                        label: 'Delete',
                        icon: Icons.delete_outline_rounded,
                        variant: FinovoButtonVariant.danger,
                        onPressed: () {
                          store.deleteTransaction(transaction.id);
                          Navigator.of(sheetCtx).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: FinovoSpacing.sm),
                    Expanded(
                      child: FinovoButton(
                        label: 'Save Changes',
                        onPressed: () {
                          final amount =
                              double.tryParse(amountCtrl.text.trim()) ??
                              transaction.amount;
                          store.updateTransaction(
                            transaction.copyWith(
                              title: titleCtrl.text.trim().isEmpty
                                  ? transaction.title
                                  : titleCtrl.text.trim(),
                              amount: amount > 0 ? amount : transaction.amount,
                              type: type,
                              categoryId: selectedCategoryId,
                            ),
                          );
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

  static Future<void> showMonthlyBudgetModal(BuildContext context) {
    final store = FinovoScope.of(context);
    final controller = TextEditingController(
      text: store.monthlyBudget.round().toString(),
    );

    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Monthly Budget',
      builder: (sheetCtx) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FinovoInputField(
              label: 'Monthly Limit (${store.currency.symbol})',
              hint: 'Enter amount',
              controller: controller,
              keyboardType: TextInputType.number,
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
                    label: 'Save',
                    onPressed: () {
                      final parsed = double.tryParse(controller.text.trim());
                      if (parsed != null && parsed > 0) {
                        store.setMonthlyBudget(parsed);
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
  }

  static Future<void> showSetCategoryBudget(
    BuildContext context, {
    CategoryModel? initialCategory,
  }) {
    final store = FinovoScope.of(context);
    var selectedCategoryId = initialCategory?.id ?? store.categories.first.id;
    final amountCtrl = TextEditingController(
      text: initialCategory?.budgetLimit != null
          ? initialCategory!.budgetLimit!.round().toString()
          : '',
    );

    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Add Budget',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final colors = ctx.finovoColors;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinovoInputField(
                  label: 'Limit (${store.currency.symbol})',
                  hint: 'Enter amount',
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Category',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                _CategoryGrid(
                  categories: store.categories,
                  selectedId: selectedCategoryId,
                  onSelect: (id) {
                    final cat = store.categoryById(id);
                    setSheetState(() {
                      selectedCategoryId = id;
                      amountCtrl.text = cat.budgetLimit != null
                          ? cat.budgetLimit!.round().toString()
                          : '';
                    });
                  },
                ),
                const SizedBox(height: FinovoSpacing.lg),
                FinovoButton(
                  label: 'Add Budget',
                  expand: true,
                  onPressed: () {
                    final parsed = double.tryParse(amountCtrl.text.trim());
                    store.setCategoryBudget(selectedCategoryId, parsed);
                    Navigator.of(sheetCtx).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<void> showAddOrEditCategory(
    BuildContext context, {
    CategoryModel? existing,
  }) {
    final store = FinovoScope.of(context);
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var selectedIcon = existing?.icon ?? FinovoIconCatalog.icons.first;
    var selectedColor = existing?.color ?? FinovoIconCatalog.colors.first;
    var showCustomHue = false;

    return FinovoBottomSheet.show<void>(
      context: context,
      title: existing == null ? 'Add Category' : 'Edit Category',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final colors = ctx.finovoColors;
            final hsv = HSVColor.fromColor(selectedColor);
            final hexRgb = selectedColor.toARGB32() & 0x00FFFFFF;
            final hexLabel =
                '#${hexRgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Live badge preview + name input
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 1),
                      child: FinovoCategoryBadge(
                        icon: selectedIcon,
                        color: selectedColor,
                        size: 42,
                        softBackground: true,
                      ),
                    ),
                    const SizedBox(width: FinovoSpacing.sm),
                    Expanded(
                      child: FinovoInputField(
                        label: 'Category Name',
                        hint: 'e.g., Subscriptions',
                        controller: nameCtrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FinovoSpacing.md),

                // Color Palette header + hex readout
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Color Palette',
                        style: FinovoTypography.labelM.copyWith(
                          color: colors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Text(
                      hexLabel,
                      style: FinovoTypography.labelS.copyWith(
                        color: colors.muted,
                        fontFeatures: FinovoTypography.tabularFigures,
                      ),
                    ),
                    const SizedBox(width: FinovoSpacing.xs),
                    GestureDetector(
                      onTap: () =>
                          setSheetState(() => showCustomHue = !showCustomHue),
                      child: Text(
                        showCustomHue ? 'Presets' : 'Custom',
                        style: FinovoTypography.labelS.copyWith(
                          color: colors.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FinovoSpacing.xs),

                if (showCustomHue)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FinovoSpacing.sm,
                      vertical: FinovoSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      borderRadius: FinovoRadii.mdAll,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              'Hue',
                              style: FinovoTypography.labelS.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(ctx).copyWith(
                                  trackHeight: 6,
                                  activeTrackColor: selectedColor,
                                  inactiveTrackColor: colors.border,
                                  thumbColor: selectedColor,
                                  overlayColor: selectedColor.withValues(
                                    alpha: 0.16,
                                  ),
                                ),
                                child: Slider(
                                  value: hsv.hue,
                                  min: 0,
                                  max: 360,
                                  onChanged: (hue) {
                                    setSheetState(() {
                                      selectedColor = HSVColor.fromAHSV(
                                        1,
                                        hue,
                                        hsv.saturation.clamp(0.45, 0.92),
                                        hsv.value.clamp(0.65, 0.98),
                                      ).toColor();
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Shade',
                              style: FinovoTypography.labelS.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(ctx).copyWith(
                                  trackHeight: 6,
                                  activeTrackColor: selectedColor,
                                  inactiveTrackColor: colors.border,
                                  thumbColor: selectedColor,
                                  overlayColor: selectedColor.withValues(
                                    alpha: 0.16,
                                  ),
                                ),
                                child: Slider(
                                  value: hsv.saturation,
                                  min: 0.15,
                                  max: 1.0,
                                  onChanged: (sat) {
                                    setSheetState(() {
                                      selectedColor = hsv
                                          .withSaturation(sat)
                                          .toColor();
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      for (final c in FinovoIconCatalog.colors)
                        GestureDetector(
                          onTap: () => setSheetState(() => selectedColor = c),
                          child: AnimatedContainer(
                            duration: FinovoDurations.fast,
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: selectedColor.toARGB32() == c.toARGB32()
                                  ? Border.all(
                                      color: colors.textPrimary,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: selectedColor.toARGB32() == c.toARGB32()
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: c.computeLuminance() > 0.55
                                        ? const Color(0xFF0F172A)
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: FinovoSpacing.md),

                // Compact, borderless scrollable Icon Library
                Row(
                  children: [
                    Text(
                      'Choose Icon',
                      style: FinovoTypography.labelM.copyWith(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${FinovoIconCatalog.icons.length} icons',
                      style: FinovoTypography.labelS.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FinovoSpacing.xs),
                Container(
                  height: 210,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.elevated.withValues(alpha: 0.45),
                    borderRadius: FinovoRadii.mdAll,
                  ),
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                          childAspectRatio: 1,
                        ),
                    itemCount: FinovoIconCatalog.icons.length,
                    itemBuilder: (context, index) {
                      final icon = FinovoIconCatalog.icons[index];
                      final isSelected = icon == selectedIcon;
                      return Tooltip(
                        message: 'Select icon',
                        child: InkWell(
                          onTap: () => setSheetState(() => selectedIcon = icon),
                          borderRadius: FinovoRadii.smAll,
                          child: AnimatedContainer(
                            duration: FinovoDurations.fast,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? selectedColor.withValues(alpha: 0.22)
                                  : Colors.transparent,
                              borderRadius: FinovoRadii.smAll,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              icon,
                              size: 22,
                              color: isSelected
                                  ? selectedColor
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: FinovoSpacing.md),
                FinovoButton(
                  label: existing == null ? 'Add Category' : 'Save Changes',
                  expand: true,
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    if (existing == null) {
                      store.addCategory(
                        name: name,
                        icon: selectedIcon,
                        color: selectedColor,
                      );
                    } else {
                      store.updateCategory(
                        existing.copyWith(
                          name: name,
                          icon: selectedIcon,
                          color: selectedColor,
                        ),
                      );
                    }
                    Navigator.of(sheetCtx).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<void> showAddRecurring(BuildContext context) {
    final store = FinovoScope.of(context);
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    var type = TransactionType.expense;
    var frequency = RecurringFrequency.monthly;
    var selectedCategoryId = store.categories.first.id;

    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Add Recurring',
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final colors = ctx.finovoColors;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinovoInputField(
                  label: 'Title',
                  hint: 'Enter amount or bill name',
                  controller: titleCtrl,
                ),
                const SizedBox(height: FinovoSpacing.sm),
                FinovoInputField(
                  label: 'Amount (${store.currency.symbol})',
                  hint: 'Enter amount',
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Type',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                FinovoSegmentedControl<TransactionType>(
                  items: const [TransactionType.expense, TransactionType.income],
                  selected: type,
                  labelBuilder: (t) =>
                      t == TransactionType.expense ? 'Expense' : 'Income',
                  activeColorBuilder: (t, c) =>
                      t == TransactionType.income ? c.primaryGreen : c.textPrimary,
                  onChanged: (next) => setSheetState(() => type = next),
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Frequency',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                FinovoSegmentedControl<RecurringFrequency>(
                  items: RecurringFrequency.values,
                  selected: frequency,
                  height: FinovoSizes.frequencyPillHeight,
                  labelBuilder: (f) => switch (f) {
                    RecurringFrequency.daily => 'Daily',
                    RecurringFrequency.weekly => 'Weekly',
                    RecurringFrequency.monthly => 'Monthly',
                    RecurringFrequency.yearly => 'Yearly',
                  },
                  onChanged: (next) => setSheetState(() => frequency = next),
                ),
                const SizedBox(height: FinovoSpacing.md),
                Text(
                  'Category',
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: FinovoSpacing.xs),
                _CategoryGrid(
                  categories: store.categories,
                  selectedId: selectedCategoryId,
                  onSelect: (id) => setSheetState(() => selectedCategoryId = id),
                ),
                const SizedBox(height: FinovoSpacing.lg),
                FinovoButton(
                  label: 'Add Recurring Transaction',
                  expand: true,
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (amount <= 0) return;
                    store.addRecurringTransaction(
                      title: titleCtrl.text,
                      amount: amount,
                      type: type,
                      categoryId: selectedCategoryId,
                      frequency: frequency,
                    );
                    Navigator.of(sheetCtx).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<void> showCurrencyPicker(BuildContext context) {
    final store = FinovoScope.of(context);

    return FinovoBottomSheet.show<void>(
      context: context,
      title: 'Select Currency',
      builder: (sheetCtx) {
        return Column(
          children: [
            for (final option in CurrencyOption.all) ...[
              Builder(
                builder: (ctx) {
                  final colors = ctx.finovoColors;
                  final isSelected = option.code == store.currency.code;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: FinovoSpacing.xs),
                    child: FinovoCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FinovoSpacing.md,
                        vertical: FinovoSpacing.sm,
                      ),
                      backgroundColor:
                          isSelected ? colors.greenSoftBg : colors.elevated,
                      borderColor:
                          isSelected ? colors.primaryGreen : colors.border,
                      onTap: () {
                        store.setCurrency(option);
                        Navigator.of(sheetCtx).pop();
                      },
                      child: Row(
                        children: [
                          Text(
                            option.symbol,
                            style: FinovoTypography.heading4.copyWith(
                              color: isSelected
                                  ? colors.primaryGreen
                                  : colors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: FinovoSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.name,
                                  style: FinovoTypography.bodyM.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  option.displayCode,
                                  style: FinovoTypography.labelS.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle_rounded,
                              color: colors.primaryGreen,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  final List<CategoryModel> categories;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: FinovoSpacing.xs + 2,
        crossAxisSpacing: FinovoSpacing.xs + 2,
        childAspectRatio: 1.0,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return FinovoCategoryTile(
          label: cat.name,
          icon: cat.icon,
          color: cat.color,
          isSelected: cat.id == selectedId,
          onTap: () => onSelect(cat.id),
        );
      },
    );
  }
}
