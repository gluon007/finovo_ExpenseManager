import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';
import '../services/app_icon_service.dart';

/// Release builds (e.g. `flutter build apk`) start clean with zero mock data.
/// Override explicitly via `--dart-define=FINOVO_DEMO_DATA=false` or `true`.
const bool _kDefaultSeedDemoData = bool.fromEnvironment(
  'FINOVO_DEMO_DATA',
  defaultValue: !kReleaseMode,
);

/// Shared in-memory state store powering all 5 Finovo pages and modals.
class FinovoStore extends ChangeNotifier {
  FinovoStore({bool seedDemoData = _kDefaultSeedDemoData})
    : _monthlyBudget = seedDemoData ? 5000 : 0 {
    _categories = _defaultCategories(includeDemoBudgets: seedDemoData);
    _transactions = seedDemoData ? _seedTransactions() : <TransactionModel>[];
    _loadActiveAppIcon();
  }

  static const int currentYear = 2026;
  static const int currentMonth = 4; // April 2026 (matches Figma mock screens)

  double _monthlyBudget;
  CurrencyOption _currency = CurrencyOption.inr;
  FinovoAppIcon _appIcon = FinovoAppIcon.dark;
  bool _dailyReminder = true;
  StatsPeriod _statsPeriod = StatsPeriod.month;
  late List<CategoryModel> _categories;
  late List<TransactionModel> _transactions;
  final List<RecurringTransactionModel> _recurring = [];

  double get monthlyBudget => _monthlyBudget;
  CurrencyOption get currency => _currency;
  FinovoAppIcon get appIcon => _appIcon;
  bool get dailyReminder => _dailyReminder;
  StatsPeriod get statsPeriod => _statsPeriod;
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<RecurringTransactionModel> get recurring =>
      List.unmodifiable(_recurring);

  // ── Formatting Helpers ─────────────────────────────────────────────────────
  String formatAmount(double value, {bool decimals = false}) {
    final absVal = value.abs();
    final formatted = decimals
        ? absVal.toStringAsFixed(2)
        : absVal.round().toString();
    return '${_currency.symbol}$formatted';
  }

  String formatDateShort(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String formatMonthYear(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  // ── Derived Metrics ────────────────────────────────────────────────────────
  CategoryModel categoryById(String id) {
    return _categories.firstWhere(
      (c) => c.id == id,
      orElse: () => _categories.last,
    );
  }

  List<TransactionModel> get currentMonthExpenses {
    return _transactions
        .where(
          (tx) =>
              !tx.isIncome &&
              tx.date.year == currentYear &&
              tx.date.month == currentMonth,
        )
        .toList();
  }

  double get totalSpentCurrentMonth {
    return currentMonthExpenses.fold(0, (sum, tx) => sum + tx.amount);
  }

  double get remainingBudget => _monthlyBudget - totalSpentCurrentMonth;

  double get budgetProgress =>
      _monthlyBudget > 0 ? totalSpentCurrentMonth / _monthlyBudget : 0;

  double spentForCategory(String categoryId, {StatsPeriod? period}) {
    final factor = switch (period) {
      StatsPeriod.week => 0.28,
      StatsPeriod.year => 11.2,
      StatsPeriod.month || null => 1.0,
    };
    final base = currentMonthExpenses
        .where((tx) => tx.categoryId == categoryId)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
    return base * factor;
  }

  /// Spending categories sorted descending by current spend, omitting zero-spend items.
  List<(CategoryModel category, double amount, int percent)> spendingBreakdown({
    StatsPeriod? period,
  }) {
    final entries = <(CategoryModel, double)>[];
    var total = 0.0;
    for (final cat in _categories) {
      final amount = spentForCategory(cat.id, period: period);
      if (amount > 0) {
        entries.add((cat, amount));
        total += amount;
      }
    }
    entries.sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (final (cat, amount) in entries)
        (cat, amount, total > 0 ? ((amount / total) * 100).round() : 0),
    ];
  }

  List<TrendPoint> trendData(StatsPeriod period) {
    final currentSpent = totalSpentCurrentMonth;
    final budget = _monthlyBudget;
    if (_transactions.isEmpty && budget <= 0) {
      return switch (period) {
        StatsPeriod.week => const [
          TrendPoint(label: 'Mon', spending: 0, budget: 0),
          TrendPoint(label: 'Tue', spending: 0, budget: 0),
          TrendPoint(label: 'Wed', spending: 0, budget: 0),
          TrendPoint(label: 'Thu', spending: 0, budget: 0),
          TrendPoint(label: 'Fri', spending: 0, budget: 0),
          TrendPoint(label: 'Sat', spending: 0, budget: 0),
        ],
        StatsPeriod.month => const [
          TrendPoint(label: 'Jan', spending: 0, budget: 0),
          TrendPoint(label: 'Feb', spending: 0, budget: 0),
          TrendPoint(label: 'Mar', spending: 0, budget: 0),
          TrendPoint(label: 'Apr', spending: 0, budget: 0),
        ],
        StatsPeriod.year => const [
          TrendPoint(label: 'Q1', spending: 0, budget: 0),
          TrendPoint(label: 'Q2', spending: 0, budget: 0),
          TrendPoint(label: 'Q3', spending: 0, budget: 0),
          TrendPoint(label: 'Q4', spending: 0, budget: 0),
        ],
      };
    }
    return switch (period) {
      StatsPeriod.week => [
        TrendPoint(label: 'Mon', spending: 320, budget: budget / 7),
        TrendPoint(label: 'Tue', spending: 540, budget: budget / 7),
        TrendPoint(label: 'Wed', spending: 280, budget: budget / 7),
        TrendPoint(label: 'Thu', spending: 690, budget: budget / 7),
        TrendPoint(label: 'Fri', spending: 410, budget: budget / 7),
        TrendPoint(label: 'Sat', spending: 610, budget: budget / 7),
      ],
      StatsPeriod.month => [
        TrendPoint(label: 'Jan', spending: 3120, budget: budget),
        TrendPoint(label: 'Feb', spending: 2680, budget: budget),
        TrendPoint(label: 'Mar', spending: 3940, budget: budget),
        TrendPoint(label: 'Apr', spending: currentSpent, budget: budget),
      ],
      StatsPeriod.year => [
        TrendPoint(label: 'Q1', spending: 9740, budget: budget * 3),
        TrendPoint(
          label: 'Q2',
          spending: currentSpent + 5400,
          budget: budget * 3,
        ),
        TrendPoint(label: 'Q3', spending: 8820, budget: budget * 3),
        TrendPoint(label: 'Q4', spending: 10250, budget: budget * 3),
      ],
    };
  }

  // ── Mutations ──────────────────────────────────────────────────────────────
  void setMonthlyBudget(double amount) {
    if (amount <= 0) return;
    _monthlyBudget = amount;
    notifyListeners();
  }

  void setCurrency(CurrencyOption next) {
    if (next.code == _currency.code) return;
    _currency = next;
    notifyListeners();
  }

  Future<void> _loadActiveAppIcon() async {
    final active = await FinovoAppIconService.getCurrentIcon();
    if (active != _appIcon) {
      _appIcon = active;
      notifyListeners();
    }
  }

  Future<void> setAppIcon(FinovoAppIcon icon) async {
    if (_appIcon == icon) return;
    _appIcon = icon;
    notifyListeners();
    await FinovoAppIconService.setIcon(icon);
  }

  void setDailyReminder(bool enabled) {
    _dailyReminder = enabled;
    notifyListeners();
  }

  void setStatsPeriod(StatsPeriod period) {
    if (_statsPeriod == period) return;
    _statsPeriod = period;
    notifyListeners();
  }

  ({String title, double? amount, TransactionType type, String categoryId})
  parseQuickInput(String rawInput) {
    final trimmed = rawInput.trim();
    final match = RegExp(r'^([+-]?\d+(?:\.\d+)?)\s*(.*)$').firstMatch(trimmed);
    final hasAmount = match != null;
    final rawAmount = hasAmount ? double.tryParse(match.group(1) ?? '') : null;
    final isIncome = trimmed.startsWith('+');
    final rawTitle = hasAmount ? (match.group(2)?.trim() ?? '') : trimmed;
    final title = rawTitle.isNotEmpty
        ? rawTitle[0].toUpperCase() + rawTitle.substring(1)
        : '';
    return (
      title: title,
      amount: rawAmount?.abs(),
      type: isIncome ? TransactionType.income : TransactionType.expense,
      categoryId: _guessCategoryId(title),
    );
  }

  TransactionModel addQuickTransaction(String rawInput) {
    final parsed = parseQuickInput(rawInput);
    final title = parsed.title.isNotEmpty
        ? parsed.title
        : (parsed.type == TransactionType.income
              ? 'Quick Income'
              : 'Quick Expense');
    final tx = TransactionModel(
      id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      amount: parsed.amount ?? 100,
      type: parsed.type,
      categoryId: parsed.categoryId,
      date: DateTime(currentYear, currentMonth, 26),
    );
    _transactions.insert(0, tx);
    notifyListeners();
    return tx;
  }

  void addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    DateTime? date,
  }) {
    _transactions.insert(
      0,
      TransactionModel(
        id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim().isEmpty ? categoryById(categoryId).name : title.trim(),
        amount: amount,
        type: type,
        categoryId: categoryId,
        date: date ?? DateTime(currentYear, currentMonth, 26),
      ),
    );
    notifyListeners();
  }

  void updateTransaction(TransactionModel updated) {
    final idx = _transactions.indexWhere((tx) => tx.id == updated.id);
    if (idx == -1) return;
    _transactions[idx] = updated;
    notifyListeners();
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
  }

  void setCategoryBudget(String categoryId, double? limit) {
    final idx = _categories.indexWhere((c) => c.id == categoryId);
    if (idx == -1) return;
    _categories[idx] = limit == null || limit <= 0
        ? _categories[idx].copyWith(clearBudget: true)
        : _categories[idx].copyWith(budgetLimit: limit);
    notifyListeners();
  }

  void addCategory({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _categories.add(
      CategoryModel(
        id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateCategory(CategoryModel updated) {
    final idx = _categories.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _categories[idx] = updated;
    notifyListeners();
  }

  void deleteCategory(String id) {
    if (_categories.length <= 1) return;
    _categories.removeWhere((c) => c.id == id);
    final fallbackId = _categories.last.id;
    _transactions = [
      for (final tx in _transactions)
        tx.categoryId == id ? tx.copyWith(categoryId: fallbackId) : tx,
    ];
    for (var i = 0; i < _recurring.length; i++) {
      final item = _recurring[i];
      if (item.categoryId == id) {
        _recurring[i] = RecurringTransactionModel(
          id: item.id,
          title: item.title,
          amount: item.amount,
          type: item.type,
          categoryId: fallbackId,
          frequency: item.frequency,
        );
      }
    }
    notifyListeners();
  }

  void addRecurringTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    required RecurringFrequency frequency,
  }) {
    _recurring.add(
      RecurringTransactionModel(
        id: 'rec-${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim().isEmpty
            ? categoryById(categoryId).name
            : title.trim(),
        amount: amount,
        type: type,
        categoryId: categoryId,
        frequency: frequency,
      ),
    );
    notifyListeners();
  }

  void deleteRecurringTransaction(String id) {
    _recurring.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  String _guessCategoryId(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('grocery') || lower.contains('grocer') || lower.contains('milk')) {
      return 'groceries';
    }
    if (lower.contains('rent') || lower.contains('house')) return 'housing';
    if (lower.contains('bill') || lower.contains('electric') || lower.contains('wifi')) {
      return 'utilities';
    }
    if (lower.contains('gas') || lower.contains('uber') || lower.contains('fuel')) {
      return 'transport';
    }
    if (lower.contains('dinner') || lower.contains('coffee') || lower.contains('food') || lower.contains('lunch')) {
      return 'food';
    }
    if (lower.contains('movie') || lower.contains('game') || lower.contains('netflix')) {
      return 'entertainment';
    }
    if (lower.contains('shop') || lower.contains('amazon')) return 'shopping';
    if (lower.contains('doctor') || lower.contains('med')) return 'health';
    return 'others';
  }

  // ── Starter Categories (always mutable!) ───────────────────────────────────
  List<CategoryModel> _defaultCategories({required bool includeDemoBudgets}) => [
    CategoryModel(
      id: 'groceries',
      name: 'Groceries',
      icon: Icons.shopping_cart_outlined,
      color: FinovoColors.catGroceries,
      budgetLimit: includeDemoBudgets ? 800 : null,
    ),
    CategoryModel(
      id: 'housing',
      name: 'Housing',
      icon: Icons.home_outlined,
      color: FinovoColors.catHousing,
      budgetLimit: includeDemoBudgets ? 2000 : null,
    ),
    CategoryModel(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_car_outlined,
      color: FinovoColors.catTransport,
      budgetLimit: includeDemoBudgets ? 400 : null,
    ),
    CategoryModel(
      id: 'food',
      name: 'Food & Dining',
      icon: Icons.restaurant_outlined,
      color: FinovoColors.catFood,
      budgetLimit: includeDemoBudgets ? 600 : null,
    ),
    CategoryModel(
      id: 'entertainment',
      name: 'Entertainment',
      icon: Icons.movie_outlined,
      color: FinovoColors.catEntertainment,
      budgetLimit: includeDemoBudgets ? 300 : null,
    ),
    CategoryModel(
      id: 'health',
      name: 'Health',
      icon: Icons.favorite_outline_rounded,
      color: FinovoColors.catHealth,
    ),
    CategoryModel(
      id: 'utilities',
      name: 'Utilities',
      icon: Icons.bolt_rounded,
      color: FinovoColors.catUtilities,
    ),
    CategoryModel(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: FinovoColors.catShopping,
    ),
    CategoryModel(
      id: 'education',
      name: 'Education',
      icon: Icons.school_outlined,
      color: FinovoColors.catEducation,
    ),
    CategoryModel(
      id: 'travel',
      name: 'Travel',
      icon: Icons.flight_outlined,
      color: FinovoColors.catTravel,
    ),
    CategoryModel(
      id: 'gifts',
      name: 'Gifts',
      icon: Icons.card_giftcard_outlined,
      color: FinovoColors.catGifts,
    ),
    CategoryModel(
      id: 'others',
      name: 'Others',
      icon: Icons.more_horiz_rounded,
      color: FinovoColors.catOthers,
    ),
  ];

  List<TransactionModel> _seedTransactions() => [
    TransactionModel(
      id: 'tx-1',
      title: 'Electricity & Internet',
      amount: 1800,
      type: TransactionType.expense,
      categoryId: 'utilities',
      date: DateTime(2026, 4, 24),
    ),
    TransactionModel(
      id: 'tx-2',
      title: 'Monthly Salary',
      amount: 6500,
      type: TransactionType.income,
      categoryId: 'others',
      date: DateTime(2026, 4, 1),
    ),
    TransactionModel(
      id: 'tx-3',
      title: 'Weekly groceries',
      amount: 450,
      type: TransactionType.expense,
      categoryId: 'groceries',
      date: DateTime(2026, 4, 20),
    ),
    TransactionModel(
      id: 'tx-4',
      title: 'Weekend Shopping',
      amount: 200,
      type: TransactionType.expense,
      categoryId: 'shopping',
      date: DateTime(2026, 4, 19),
    ),
    TransactionModel(
      id: 'tx-5',
      title: 'Gas refill',
      amount: 120,
      type: TransactionType.expense,
      categoryId: 'transport',
      date: DateTime(2026, 4, 18),
    ),
    TransactionModel(
      id: 'tx-6',
      title: 'Dinner with friends',
      amount: 85,
      type: TransactionType.expense,
      categoryId: 'food',
      date: DateTime(2026, 4, 15),
    ),
    TransactionModel(
      id: 'tx-7',
      title: 'Movie tickets',
      amount: 45,
      type: TransactionType.expense,
      categoryId: 'entertainment',
      date: DateTime(2026, 4, 12),
    ),
    TransactionModel(
      id: 'tx-8',
      title: 'Pharmacy essentials',
      amount: 105,
      type: TransactionType.expense,
      categoryId: 'health',
      date: DateTime(2026, 4, 9),
    ),
    TransactionModel(
      id: 'tx-9',
      title: 'Miscellaneous',
      amount: 45,
      type: TransactionType.expense,
      categoryId: 'others',
      date: DateTime(2026, 4, 6),
    ),
    // Previous month for multi-month History grouping
    TransactionModel(
      id: 'tx-10',
      title: 'Monthly rent',
      amount: 1800,
      type: TransactionType.expense,
      categoryId: 'housing',
      date: DateTime(2026, 3, 5),
    ),
    TransactionModel(
      id: 'tx-11',
      title: 'Grocery run',
      amount: 520,
      type: TransactionType.expense,
      categoryId: 'groceries',
      date: DateTime(2026, 3, 18),
    ),
    TransactionModel(
      id: 'tx-12',
      title: 'Freelance payout',
      amount: 1200,
      type: TransactionType.income,
      categoryId: 'others',
      date: DateTime(2026, 3, 22),
    ),
  ];
}

class FinovoScope extends InheritedNotifier<FinovoStore> {
  const FinovoScope({
    super.key,
    required FinovoStore store,
    required super.child,
  }) : super(notifier: store);

  static FinovoStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FinovoScope>();
    assert(scope != null && scope.notifier != null, 'No FinovoScope found.');
    return scope!.notifier!;
  }
}
