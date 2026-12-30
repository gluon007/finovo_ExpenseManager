import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'finovo_button.dart';
import 'finovo_card.dart';
import 'finovo_input_field.dart';

enum FinovoTransactionFilter { all, income, expense }

/// Filter pill bar (`All`, `Income`, `Expense` + `Filters` popover trigger)
/// matching the `Filter Dark` / `Filter Light` Figma components.
class FinovoFilterBar extends StatefulWidget {
  const FinovoFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.fromDate,
    this.toDate,
    this.onDateRangeChanged,
  });

  final FinovoTransactionFilter selectedFilter;
  final ValueChanged<FinovoTransactionFilter> onFilterChanged;
  final DateTime? fromDate;
  final DateTime? toDate;
  final void Function(DateTime? from, DateTime? to)? onDateRangeChanged;

  @override
  State<FinovoFilterBar> createState() => _FinovoFilterBarState();
}

class _FinovoFilterBarState extends State<FinovoFilterBar> {
  bool _expanded = false;
  DateTime? _draftFrom;
  DateTime? _draftTo;

  @override
  void initState() {
    super.initState();
    _draftFrom = widget.fromDate;
    _draftTo = widget.toDate;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Choose Date';
    final y = date.year;
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final initial = (isFrom ? _draftFrom : _draftTo) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _draftFrom = picked;
      } else {
        _draftTo = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final hasDateFilter = widget.fromDate != null || widget.toDate != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _FilterPill(
                      label: 'All',
                      isSelected:
                          widget.selectedFilter == FinovoTransactionFilter.all,
                      onTap: () =>
                          widget.onFilterChanged(FinovoTransactionFilter.all),
                    ),
                    const SizedBox(width: FinovoSpacing.xs),
                    _FilterPill(
                      label: 'Income',
                      isSelected: widget.selectedFilter ==
                          FinovoTransactionFilter.income,
                      onTap: () => widget.onFilterChanged(
                        FinovoTransactionFilter.income,
                      ),
                    ),
                    const SizedBox(width: FinovoSpacing.xs),
                    _FilterPill(
                      label: 'Expense',
                      isSelected: widget.selectedFilter ==
                          FinovoTransactionFilter.expense,
                      onTap: () => widget.onFilterChanged(
                        FinovoTransactionFilter.expense,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: FinovoSpacing.xs),
            Material(
              color: (_expanded || hasDateFilter)
                  ? colors.greenSoftBg
                  : colors.elevated,
              borderRadius: FinovoRadii.pillAll,
              child: InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                borderRadius: FinovoRadii.pillAll,
                child: Container(
                  height: FinovoSizes.filterBarHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: FinovoSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: FinovoRadii.pillAll,
                    border: Border.all(
                      color: (_expanded || hasDateFilter)
                          ? colors.primaryGreen
                          : colors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 16,
                        color: (_expanded || hasDateFilter)
                            ? colors.primaryGreen
                            : colors.textSecondary,
                      ),
                      const SizedBox(width: FinovoSpacing.xxs + 2),
                      Text(
                        'Filters',
                        style: FinovoTypography.labelM.copyWith(
                          color: (_expanded || hasDateFilter)
                              ? colors.primaryGreen
                              : colors.textPrimary,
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
        AnimatedCrossFade(
          duration: FinovoDurations.fast,
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: FinovoSpacing.sm),
            child: FinovoCard(
              padding: const EdgeInsets.all(FinovoSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FinovoInputField(
                          label: 'From Date',
                          hint: _formatDate(_draftFrom),
                          readOnly: true,
                          suffixIcon: Icons.calendar_today_outlined,
                          onTap: () => _pickDate(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: FinovoSpacing.sm),
                      Expanded(
                        child: FinovoInputField(
                          label: 'To Date',
                          hint: _formatDate(_draftTo),
                          readOnly: true,
                          suffixIcon: Icons.calendar_today_outlined,
                          onTap: () => _pickDate(isFrom: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FinovoSpacing.md),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _draftFrom = null;
                            _draftTo = null;
                            _expanded = false;
                          });
                          widget.onDateRangeChanged?.call(null, null);
                        },
                        child: Text(
                          'Clear All',
                          style: FinovoTypography.button.copyWith(
                            color: colors.red,
                          ),
                        ),
                      ),
                      const Spacer(),
                      FinovoButton(
                        label: 'Apply',
                        height: 36,
                        onPressed: () {
                          setState(() => _expanded = false);
                          widget.onDateRangeChanged?.call(
                            _draftFrom,
                            _draftTo,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return Material(
      color: isSelected ? colors.primaryGreen : colors.elevated,
      borderRadius: FinovoRadii.pillAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: FinovoRadii.pillAll,
        child: AnimatedContainer(
          duration: FinovoDurations.fast,
          curve: FinovoDurations.standard,
          height: FinovoSizes.filterBarHeight,
          padding: const EdgeInsets.symmetric(horizontal: FinovoSpacing.sm + 2),
          decoration: BoxDecoration(
            borderRadius: FinovoRadii.pillAll,
            border: Border.all(
              color: isSelected ? colors.primaryGreen : colors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: FinovoTypography.labelM.copyWith(
              color: isSelected ? colors.onAccent : colors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
