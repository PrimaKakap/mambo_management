//lib/data/models/transaction_category.dart
import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class TransactionCategoryItem {
  final String id;
  final String name;
  final IconData icon;
  final TransactionType type;

  const TransactionCategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
  });

  static const List<TransactionCategoryItem> expenseCategories = [
    TransactionCategoryItem(
      id: 'exp_food',
      name: 'Makanan minuman',
      icon: Icons.restaurant,
      type: TransactionType.expense,
    ),
    TransactionCategoryItem(
      id: 'exp_transport',
      name: 'Transportasi',
      icon: Icons.moped,
      type: TransactionType.expense,
    ),
    TransactionCategoryItem(
      id: 'exp_home',
      name: 'Kebutuhan rumah dan pribadi',
      icon: Icons.home,
      type: TransactionType.expense,
    ),
    TransactionCategoryItem(
      id: 'exp_lifestyle',
      name: 'Gaya hidup dan hiburan',
      icon: Icons.celebration,
      type: TransactionType.expense,
    ),
    TransactionCategoryItem(
      id: 'exp_social',
      name: 'Sosial dan donasi',
      icon: Icons.favorite,
      type: TransactionType.expense,
    ),
    TransactionCategoryItem(
      id: 'exp_bills',
      name: 'Tagihan',
      icon: Icons.receipt_long,
      type: TransactionType.expense,
    ),
    TransactionCategoryItem(
      id: 'exp_other',
      name: 'Lainnya',
      icon: Icons.more_horiz,
      type: TransactionType.expense,
    ),
  ];

  static const List<TransactionCategoryItem> incomeCategories = [
    TransactionCategoryItem(
      id: 'inc_salary',
      name: 'Gaji',
      icon: Icons.payments,
      type: TransactionType.income,
    ),
    TransactionCategoryItem(
      id: 'inc_bonus',
      name: 'Bonus dan tunjangan',
      icon: Icons.savings,
      type: TransactionType.income,
    ),
    TransactionCategoryItem(
      id: 'inc_business',
      name: 'Usaha atau sampingan',
      icon: Icons.groups,
      type: TransactionType.income,
    ),
    TransactionCategoryItem(
      id: 'inc_invest',
      name: 'Investasi',
      icon: Icons.monetization_on,
      type: TransactionType.income,
    ),
    TransactionCategoryItem(
      id: 'inc_sales',
      name: 'Penjualan barang',
      icon: Icons.local_offer,
      type: TransactionType.income,
    ),
    TransactionCategoryItem(
      id: 'inc_gift',
      name: 'Hadiah dan pemberian',
      icon: Icons.card_giftcard,
      type: TransactionType.income,
    ),
    TransactionCategoryItem(
      id: 'inc_other',
      name: 'Lainnya',
      icon: Icons.more_horiz,
      type: TransactionType.income,
    ),
  ];

  static TransactionCategoryItem findById(String id) {
    final all = [...expenseCategories, ...incomeCategories];
    return all.firstWhere(
      (item) => item.id == id,
      orElse: () => const TransactionCategoryItem(
        id: 'unknown',
        name: 'Lainnya',
        icon: Icons.more_horiz,
        type: TransactionType.expense,
      ),
    );
  }
}