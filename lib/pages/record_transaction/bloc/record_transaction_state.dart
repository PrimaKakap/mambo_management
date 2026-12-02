//lib/pages/record_transaction/bloc/record_transaction_state.dart
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../data/models/transaction_category.dart';
import '../../../data/models/transaction_entry_draft.dart';

class RecordedBatchResult {
  final TransactionCategoryItem category;
  final List<({String name, double amount})> items;

  const RecordedBatchResult({
    required this.category,
    required this.items,
  });

  double get totalAmount =>
      items.fold(0.0, (sum, item) => sum + item.amount);
}

class RecordTransactionState extends Equatable {
  final TransactionCategoryItem category;
  final List<TransactionEntryDraft> entries;
  final int revision; // Memaksa rebuild saat properti internal draft berubah
  final String? warningMessage;
  final FocusNode? targetFocus;
  final bool shouldScrollToBottom;
  final RecordedBatchResult? submittedResult;

  const RecordTransactionState({
    required this.category,
    required this.entries,
    this.revision = 0,
    this.warningMessage,
    this.targetFocus,
    this.shouldScrollToBottom = false,
    this.submittedResult,
  });

  RecordTransactionState copyWith({
    List<TransactionEntryDraft>? entries,
    int? revision,
    String? warningMessage,
    FocusNode? targetFocus,
    bool shouldScrollToBottom = false,
    RecordedBatchResult? submittedResult,
  }) {
    return RecordTransactionState(
      category: category,
      entries: entries ?? this.entries,
      revision: revision ?? (this.revision + 1),
      warningMessage: warningMessage,
      targetFocus: targetFocus,
      shouldScrollToBottom: shouldScrollToBottom,
      submittedResult: submittedResult,
    );
  }

  @override
  List<Object?> get props => [
        category,
        entries,
        revision,
        warningMessage,
        targetFocus,
        shouldScrollToBottom,
        submittedResult,
      ];
}