import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';
import '../state/finovo_store.dart';
import '../widgets/finovo_modals.dart';

/// 2. History — matches Figma Version 1 `History`.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  FinovoTransactionFilter _filter = FinovoTransactionFilter.all;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final store = FinovoScope.of(context);

    final filtered = store.transactions.where((tx) {
      final matchesType = switch (_filter) {
        FinovoTransactionFilter.all => true,
        FinovoTransactionFilter.income => tx.isIncome,
        FinovoTransactionFilter.expense => !tx.isIncome,
      };
      if (!matchesType) return false;

      if (_fromDate != null && tx.date.isBefore(_fromDate!)) return false;
      if (_toDate != null && tx.date.isAfter(_toDate!)) return false;

      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final catName = store.categoryById(tx.categoryId).name.toLowerCase();
        if (!tx.title.toLowerCase().contains(q) && !catName.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Group by Year-Month preserving reverse chronological order.
    final grouped = <String, List<TransactionModel>>{};
    for (final tx in filtered) {
      final key = store.formatMonthYear(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        FinovoSpacing.md,
        FinovoSpacing.md,
        FinovoSpacing.md,
        180,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'History',
            style: FinovoTypography.heading3.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: FinovoSpacing.md),
          FinovoInputField(
            hint: 'Search transactions...',
            controller: _searchCtrl,
            prefixIcon: Icons.search_rounded,
            onChanged: (value) => setState(() => _query = value.trim()),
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
          if (grouped.isEmpty)
            FinovoCard(
              padding: const EdgeInsets.symmetric(
                horizontal: FinovoSpacing.md,
                vertical: FinovoSpacing.xl,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 36,
                    color: colors.muted,
                  ),
                  const SizedBox(height: FinovoSpacing.xs),
                  Text(
                    'No transactions found',
                    style: FinovoTypography.bodyM.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final entry in grouped.entries) ...[
              Builder(
                builder: (context) {
                  final net = entry.value.fold<double>(
                    0,
                    (sum, tx) => sum + (tx.isIncome ? tx.amount : -tx.amount),
                  );
                  final isNeg = net < 0;
                  final totalLabel =
                      '${isNeg ? '-' : '+'}${store.formatAmount(net, decimals: true)}';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: FinovoSpacing.md),
                    child: FinovoTransactionGroup(
                      monthLabel: entry.key,
                      totalLabel: totalLabel,
                      isNegativeTotal: isNeg,
                      children: [
                        for (final tx in entry.value)
                          Builder(
                            builder: (ctx) {
                              final cat = store.categoryById(tx.categoryId);
                              return FinovoTransactionTile(
                                title: tx.title,
                                dateLabel: store.formatDateShort(tx.date),
                                amountText: store.formatAmount(
                                  tx.amount,
                                  decimals: true,
                                ),
                                isIncome: tx.isIncome,
                                icon: cat.icon,
                                categoryColor: cat.color,
                                onTap: () => FinovoModals.showTransactionDetails(
                                  ctx,
                                  tx,
                                ),
                              );
                            },
                          ),
                      ],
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
