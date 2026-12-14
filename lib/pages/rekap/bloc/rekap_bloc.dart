//lib/pages/rekap/bloc/rekap_bloc.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/database/transaction_dao.dart';
import '../../../data/models/transaction_category.dart';
import '../../../data/models/transaction_record.dart';
import 'rekap_event.dart';
import 'rekap_state.dart';

class RekapBloc extends Bloc<RekapEvent, RekapState> {
  final TransactionDao _transactionDao;

  static const List<Color> _chartPalette = [
    Color(0xFF7E6BF1), // Ungu
    Color(0xFFFA8982), // Salmon / Merah muda
    Color(0xFF34C2DB), // Biru Tosca / Cyan
    Color(0xFFF9A83C), // Oranye
    Color(0xFF467AE8), // Biru
    Color(0xFF34C759), // Hijau
    Color(0xFF9C7A63), // Cokelat Hangat
  ];

  RekapBloc({TransactionDao? transactionDao})
      : _transactionDao = transactionDao ?? TransactionDao(),
        super(
          RekapState(
            startDate: _defaultWeekRange().start,
            endDate: _defaultWeekRange().end,
            isLoading: true,
          ),
        ) {
    on<LoadRekapData>(_onLoadRekapData);
    on<ChangeRekapPeriod>(_onChangePeriod);
    on<ChangeRekapType>(_onChangeType);
    on<ApplyCustomDateRange>(_onApplyCustomRange);
    on<ToggleCustomCalendarPicker>(_onToggleCalendarPicker);
  }

  /// Rentang "Sekarang" (7 hari terakhir hingga hari ini)
  static ({DateTime start, DateTime end}) _defaultWeekRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(const Duration(days: 6));
    return (start: weekStart, end: today);
  }

  static ({DateTime start, DateTime end}) _rangeForPeriod(
    RekapPeriod period,
    DateTime currentStart,
    DateTime currentEnd,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (period) {
      case RekapPeriod.sekarang:
        return _defaultWeekRange();
      case RekapPeriod.bulan:
        return (
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case RekapPeriod.tahun:
        return (
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31),
        );
      case RekapPeriod.custom:
        return (start: currentStart, end: currentEnd);
    }
  }

  Future<void> _recalculate(
    Emitter<RekapState> emit, {
    required RekapPeriod period,
    required TransactionType type,
    required DateTime start,
    required DateTime end,
    required bool showCalendar,
  }) async {
    final allRecords = await _transactionDao.getByDateRange(start, end);
    final filtered = allRecords.where((r) => r.type == type).toList();

    final grandTotal = filtered.fold(0.0, (sum, r) => sum + r.amount);

    // Kelompokkan berdasarkan kategori
    final Map<String, List<TransactionRecord>> grouped = {};
    for (final record in filtered) {
      grouped.putIfAbsent(record.categoryId, () => []).add(record);
    }

    final rawList = grouped.entries.map((entry) {
      final category = TransactionCategoryItem.findById(entry.key);
      final total = entry.value.fold(0.0, (sum, r) => sum + r.amount);
      final pct = grandTotal > 0 ? (total / grandTotal) * 100.0 : 0.0;
      return (
        category: category,
        total: total,
        pct: pct,
        records: entry.value,
      );
    }).toList();

    // Urutkan dari nominal terbesar ke terkecil
    rawList.sort((a, b) => b.total.compareTo(a.total));

    final summaries = <CategoryRecapSummary>[];
    for (int i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      summaries.add(
        CategoryRecapSummary(
          category: item.category,
          totalAmount: item.total,
          percentage: item.pct,
          color: _chartPalette[i % _chartPalette.length],
          records: item.records,
        ),
      );
    }

    emit(
      state.copyWith(
        period: period,
        selectedType: type,
        startDate: start,
        endDate: end,
        showCustomCalendar: showCalendar,
        summaries: summaries,
        grandTotal: grandTotal,
        isLoading: false,
      ),
    );
  }

  Future<void> _onLoadRekapData(
    LoadRekapData event,
    Emitter<RekapState> emit,
  ) async {
    final range = _rangeForPeriod(state.period, state.startDate, state.endDate);
    await _recalculate(
      emit,
      period: state.period,
      type: state.selectedType,
      start: range.start,
      end: range.end,
      showCalendar: state.showCustomCalendar,
    );
  }

  Future<void> _onChangePeriod(
    ChangeRekapPeriod event,
    Emitter<RekapState> emit,
  ) async {
    final range = _rangeForPeriod(event.period, state.startDate, state.endDate);
    final openCalendar = event.period == RekapPeriod.custom;

    await _recalculate(
      emit,
      period: event.period,
      type: state.selectedType,
      start: range.start,
      end: range.end,
      showCalendar: openCalendar,
    );
  }

  Future<void> _onChangeType(
    ChangeRekapType event,
    Emitter<RekapState> emit,
  ) async {
    await _recalculate(
      emit,
      period: state.period,
      type: event.type,
      start: state.startDate,
      end: state.endDate,
      showCalendar: false,
    );
  }

  Future<void> _onApplyCustomRange(
    ApplyCustomDateRange event,
    Emitter<RekapState> emit,
  ) async {
    await _recalculate(
      emit,
      period: RekapPeriod.custom,
      type: state.selectedType,
      start: event.startDate,
      end: event.endDate,
      showCalendar: false,
    );
  }

  void _onToggleCalendarPicker(
    ToggleCustomCalendarPicker event,
    Emitter<RekapState> emit,
  ) {
    emit(state.copyWith(showCustomCalendar: event.isOpen));
  }
}