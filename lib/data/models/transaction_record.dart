//lib/data/models/transaction_record.dart
import 'transaction_category.dart';

class TransactionRecord {
  final int? id;
  final String categoryId;
  final TransactionType type;
  final String title;
  final double amount;
  final DateTime createdAt;

  const TransactionRecord({
    this.id,
    required this.categoryId,
    required this.type,
    required this.title,
    required this.amount,
    required this.createdAt,
  });

  TransactionCategoryItem get category =>
      TransactionCategoryItem.findById(categoryId);

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category_id': categoryId,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'title': title,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TransactionRecord.fromMap(Map<String, dynamic> map) {
    return TransactionRecord(
      id: map['id'] as int?,
      categoryId: map['category_id'] as String,
      type: (map['type'] as String) == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}