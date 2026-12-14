//lib/pages/rekap/bloc/rekap_state.dart
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../data/models/transaction_category.dart';
import '../../../data/models/transaction_record.dart';

enum RekapPeriod { sekarang, bulan, tahun, custom }

class CategoryRecapSummary extends Equatable {
  final TransactionCategoryItem category;
  final double totalAmount;
  final double percentage; // 0 - 100
  final Color color;
  final List<TransactionRecord> records;

  const CategoryRecapSummary({
    required this.category,
    required this.totalAmount,
    required this.percentage,
    required this.color,
    required this.records,
  });

  @override
  List<Object?> get props => [category, totalAmount, percentage, color, records];
}

class RekapState extends Equatable {
  final RekapPeriod period;
  final TransactionType selectedType;
  final DateTime startDate;
  final DateTime endDate;
  final bool showCustomCalendar;
  final List<CategoryRecapSummary> summaries;
  final double grandTotal;
  final bool isLoading;

  const RekapState({
    this.period = RekapPeriod.sekarang,
    this.selectedType = TransactionType.expense,
    required this.startDate,
    required this.endDate,
    this.showCustomCalendar = false,
    this.summaries = const [],
    this.grandTotal = 0.0,
    this.isLoading = false,
  });

  RekapState copyWith({
    RekapPeriod? period,
    TransactionType? selectedType,
    DateTime? startDate,
    DateTime? endDate,
    bool? showCustomCalendar,
    List<CategoryRecapSummary>? summaries,
    double? grandTotal,
    bool? isLoading,
  }) {
    return RekapState(
      period: period ?? this.period,
      selectedType: selectedType ?? this.selectedType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      showCustomCalendar: showCustomCalendar ?? this.showCustomCalendar,
      summaries: summaries ?? this.summaries,
      grandTotal: grandTotal ?? this.grandTotal,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        period,
        selectedType,
        startDate,
        endDate,
        showCustomCalendar,
        summaries,
        grandTotal,
        isLoading,
      ];
}