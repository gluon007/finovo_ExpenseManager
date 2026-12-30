import 'package:material_ui/material_ui.dart';

enum TransactionType { expense, income }

enum StatsPeriod { week, month, year }

enum RecurringFrequency { daily, weekly, monthly, yearly }

@immutable
class CurrencyOption {
  const CurrencyOption({
    required this.name,
    required this.code,
    required this.symbol,
  });

  final String name;
  final String code;
  final String symbol;

  String get displayCode => '$code ($symbol)';

  static const CurrencyOption inr = CurrencyOption(
    name: 'Indian Rupee',
    code: 'INR',
    symbol: '₹',
  );
  static const CurrencyOption usd = CurrencyOption(
    name: 'US Dollar',
    code: 'USD',
    symbol: r'$',
  );
  static const CurrencyOption eur = CurrencyOption(
    name: 'Euro',
    code: 'EUR',
    symbol: '€',
  );
  static const CurrencyOption gbp = CurrencyOption(
    name: 'British Pound',
    code: 'GBP',
    symbol: '£',
  );

  static const List<CurrencyOption> all = [inr, usd, eur, gbp];
}

@immutable
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.budgetLimit,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final double? budgetLimit;

  CategoryModel copyWith({
    String? id,
    String? name,
    IconData? icon,
    Color? color,
    double? budgetLimit,
    bool clearBudget = false,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      budgetLimit: clearBudget ? null : (budgetLimit ?? this.budgetLimit),
    );
  }
}

@immutable
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final DateTime date;

  bool get isIncome => type == TransactionType.income;

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
    );
  }
}

@immutable
class RecurringTransactionModel {
  const RecurringTransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.frequency,
  });

  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final RecurringFrequency frequency;
}

class TrendPoint {
  const TrendPoint({
    required this.label,
    required this.spending,
    required this.budget,
  });

  final String label;
  final double spending;
  final double budget;
}

/// Curated icon and color library for the Add/Edit Category modal.
abstract final class FinovoIconCatalog {
  /// Harmonious 24-color palette designed for both dark and light surfaces.
  static const List<Color> colors = [
    Color(0xFF10B981), // Emerald
    Color(0xFF047857), // Forest
    Color(0xFF14B8A6), // Teal
    Color(0xFF2DD4BF), // Mint
    Color(0xFF06B6D4), // Cyan
    Color(0xFF38BDF8), // Sky
    Color(0xFF3B82F6), // Blue
    Color(0xFF2563EB), // Royal Blue
    Color(0xFF6366F1), // Indigo
    Color(0xFF818CF8), // Periwinkle
    Color(0xFF8B5CF6), // Violet
    Color(0xFFA855F7), // Purple
    Color(0xFFC084FC), // Lavender
    Color(0xFFD946EF), // Fuchsia
    Color(0xFFEC4899), // Pink
    Color(0xFFF472B6), // Blossom
    Color(0xFFFB7185), // Rose
    Color(0xFFEF4444), // Red
    Color(0xFFF97316), // Orange
    Color(0xFFF59E0B), // Amber
    Color(0xFFFBBF24), // Gold
    Color(0xFF84CC16), // Lime
    Color(0xFF94A3B8), // Slate
    Color(0xFF64748B), // Charcoal
  ];

  /// 63 expense, income, and lifestyle icons for a compact borderless picker.
  static const List<IconData> icons = [
    // Shopping & Essentials
    Icons.shopping_cart_outlined,
    Icons.shopping_bag_outlined,
    Icons.storefront_outlined,
    Icons.local_grocery_store_outlined,
    Icons.receipt_long_outlined,
    Icons.local_offer_outlined,
    Icons.redeem_outlined,
    // Home & Utilities
    Icons.home_outlined,
    Icons.apartment_outlined,
    Icons.bolt_rounded,
    Icons.water_drop_outlined,
    Icons.wifi_rounded,
    Icons.local_gas_station_outlined,
    Icons.build_outlined,
    // Food & Drink
    Icons.restaurant_outlined,
    Icons.local_cafe_outlined,
    Icons.fastfood_outlined,
    Icons.local_bar_outlined,
    Icons.bakery_dining_outlined,
    Icons.local_pizza_outlined,
    Icons.lunch_dining_outlined,
    // Transport & Travel
    Icons.directions_car_outlined,
    Icons.two_wheeler_outlined,
    Icons.directions_bus_outlined,
    Icons.train_outlined,
    Icons.flight_outlined,
    Icons.local_taxi_outlined,
    Icons.luggage_outlined,
    // Entertainment & Media
    Icons.movie_outlined,
    Icons.music_note_outlined,
    Icons.sports_esports_outlined,
    Icons.headphones_outlined,
    Icons.tv_outlined,
    Icons.camera_alt_outlined,
    Icons.theater_comedy_outlined,
    // Health & Wellness
    Icons.favorite_outline_rounded,
    Icons.medical_services_outlined,
    Icons.medication_outlined,
    Icons.fitness_center_outlined,
    Icons.spa_outlined,
    Icons.self_improvement_outlined,
    Icons.healing_outlined,
    // Work, Tech & Education
    Icons.work_outline_rounded,
    Icons.school_outlined,
    Icons.menu_book_outlined,
    Icons.laptop_mac_rounded,
    Icons.phone_android_outlined,
    Icons.subscriptions_outlined,
    Icons.cloud_outlined,
    // Finance & Savings
    Icons.account_balance_outlined,
    Icons.account_balance_wallet_outlined,
    Icons.savings_outlined,
    Icons.credit_card_outlined,
    Icons.trending_up_rounded,
    Icons.payments_outlined,
    Icons.currency_exchange_rounded,
    // Lifestyle & Misc
    Icons.pets_outlined,
    Icons.child_care_outlined,
    Icons.card_giftcard_outlined,
    Icons.volunteer_activism_outlined,
    Icons.checkroom_outlined,
    Icons.content_cut_outlined,
    Icons.more_horiz_rounded,
  ];
}
