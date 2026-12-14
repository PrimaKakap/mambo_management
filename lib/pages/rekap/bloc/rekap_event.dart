//lib/pages/rekap/bloc/rekap_event.dart
import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_category.dart';
import 'rekap_state.dart';

abstract class RekapEvent extends Equatable {
  const RekapEvent();

  @override
  List<Object?> get props => [];
}

class LoadRekapData extends RekapEvent {}

class ChangeRekapPeriod extends RekapEvent {
  final RekapPeriod period;
  const ChangeRekapPeriod(this.period);

  @override
  List<Object?> get props => [period];
}

class ChangeRekapType extends RekapEvent {
  final TransactionType type;
  const ChangeRekapType(this.type);

  @override
  List<Object?> get props => [type];
}

class ApplyCustomDateRange extends RekapEvent {
  final DateTime startDate;
  final DateTime endDate;

  const ApplyCustomDateRange({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class ToggleCustomCalendarPicker extends RekapEvent {
  final bool isOpen;
  const ToggleCustomCalendarPicker(this.isOpen);

  @override
  List<Object?> get props => [isOpen];
}