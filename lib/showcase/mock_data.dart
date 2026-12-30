import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';

class MockCategory {
  const MockCategory({
    required this.name,
    required this.icon,
    required this.color,
    this.spent = 0,
    this.budget = 1000,
  });

  final String name;
  final IconData icon;
  final Color color;
  final double spent;
  final double budget;
}

class MockTransaction {
  const MockTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.amount,
    required this.isIncome,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String category;
  final String dateLabel;
  final double amount;
  final bool isIncome;
  final IconData icon;
  final Color color;
}

abstract final class FinovoMockData {
  static const double monthlyBudget = 5000;

  static const List<MockCategory> spendingCategories = [
    MockCategory(
      name: 'Utilities',
      icon: Icons.bolt_rounded,
      color: FinovoColors.catUtilities,
      spent: 1800,
      budget: 2000,
    ),
    MockCategory(
      name: 'Groceries',
      icon: Icons.shopping_cart_outlined,
      color: FinovoColors.catGroceries,
      spent: 450,
      budget: 800,
    ),
    MockCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: FinovoColors.catShopping,
      spent: 200,
      budget: 500,
    ),
    MockCategory(
      name: 'Transport',
      icon: Icons.directions_car_outlined,
      color: FinovoColors.catTransport,
      spent: 120,
      budget: 400,
    ),
    MockCategory(
      name: 'Food & Dining',
      icon: Icons.restaurant_outlined,
      color: FinovoColors.catFood,
      spent: 85,
      budget: 300,
    ),
    MockCategory(
      name: 'Entertainment',
      icon: Icons.movie_outlined,
      color: FinovoColors.catEntertainment,
      spent: 45,
      budget: 300,
    ),
    MockCategory(
      name: 'Health',
      icon: Icons.favorite_outline_rounded,
      color: FinovoColors.catHealth,
      spent: 105,
      budget: 250,
    ),
    MockCategory(
      name: 'Others',
      icon: Icons.more_horiz_rounded,
      color: FinovoColors.catOthers,
      spent: 45,
      budget: 200,
    ),
  ];

  static const List<MockCategory> pickerCategories = [
    MockCategory(
      name: 'Groceries',
      icon: Icons.shopping_cart_outlined,
      color: FinovoColors.catGroceries,
    ),
    MockCategory(
      name: 'Housing',
      icon: Icons.home_outlined,
      color: FinovoColors.catHousing,
    ),
    MockCategory(
      name: 'Transport',
      icon: Icons.directions_car_outlined,
      color: FinovoColors.catTransport,
    ),
    MockCategory(
      name: 'Food & Dining',
      icon: Icons.restaurant_outlined,
      color: FinovoColors.catFood,
    ),
    MockCategory(
      name: 'Entertainment',
      icon: Icons.movie_outlined,
      color: FinovoColors.catEntertainment,
    ),
    MockCategory(
      name: 'Health',
      icon: Icons.favorite_outline_rounded,
      color: FinovoColors.catHealth,
    ),
    MockCategory(
      name: 'Utilities',
      icon: Icons.bolt_rounded,
      color: FinovoColors.catUtilities,
    ),
    MockCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: FinovoColors.catShopping,
    ),
    MockCategory(
      name: 'Education',
      icon: Icons.school_outlined,
      color: FinovoColors.catEducation,
    ),
    MockCategory(
      name: 'Travel',
      icon: Icons.flight_outlined,
      color: FinovoColors.catTravel,
    ),
    MockCategory(
      name: 'Gifts',
      icon: Icons.card_giftcard_outlined,
      color: FinovoColors.catGifts,
    ),
    MockCategory(
      name: 'Other',
      icon: Icons.category_outlined,
      color: FinovoColors.catOthers,
    ),
  ];

  static List<MockTransaction> initialTransactions() => [
    const MockTransaction(
      id: 't1',
      title: 'Electricity & Internet',
      category: 'Utilities',
      dateLabel: 'Apr 24, 2026',
      amount: 1800,
      isIncome: false,
      icon: Icons.bolt_rounded,
      color: FinovoColors.catUtilities,
    ),
    const MockTransaction(
      id: 't2',
      title: 'Freelance Design Payout',
      category: 'Income',
      dateLabel: 'Apr 22, 2026',
      amount: 4500,
      isIncome: true,
      icon: Icons.account_balance_wallet_outlined,
      color: FinovoColors.brandEmerald,
    ),
    const MockTransaction(
      id: 't3',
      title: 'Weekly groceries',
      category: 'Groceries',
      dateLabel: 'Apr 20, 2026',
      amount: 450,
      isIncome: false,
      icon: Icons.shopping_cart_outlined,
      color: FinovoColors.catGroceries,
    ),
    const MockTransaction(
      id: 't4',
      title: 'Gas refill',
      category: 'Transport',
      dateLabel: 'Apr 18, 2026',
      amount: 120,
      isIncome: false,
      icon: Icons.directions_car_outlined,
      color: FinovoColors.catTransport,
    ),
    const MockTransaction(
      id: 't5',
      title: 'Dinner with friends',
      category: 'Food & Dining',
      dateLabel: 'Apr 15, 2026',
      amount: 85,
      isIncome: false,
      icon: Icons.restaurant_outlined,
      color: FinovoColors.catFood,
    ),
    const MockTransaction(
      id: 't6',
      title: 'Movie tickets',
      category: 'Entertainment',
      dateLabel: 'Apr 12, 2026',
      amount: 45,
      isIncome: false,
      icon: Icons.movie_outlined,
      color: FinovoColors.catEntertainment,
    ),
  ];

  static String formatInr(double value, {bool decimals = false}) {
    final text = decimals
        ? value.toStringAsFixed(2)
        : value.round().toString();
    return '₹$text';
  }
}
