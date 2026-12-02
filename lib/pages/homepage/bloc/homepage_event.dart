//lib/pages/bloc/homepage_event.dart
import 'package:equatable/equatable.dart';

abstract class HomepageEvent extends Equatable {
  const HomepageEvent();

  @override
  List<Object?> get props => [];
}

class LoadHomepageData extends HomepageEvent {}

class ChangeSelectedDate extends HomepageEvent {
  final int dayOffset; // -1 untuk mundur sehari, +1 untuk maju sehari
  const ChangeSelectedDate(this.dayOffset);

  @override
  List<Object?> get props => [dayOffset];
}

class RecordBatchTransaction extends HomepageEvent {
  final String categoryId;
  final bool isExpense;
  final List<({String name, double amount})> items;

  const RecordBatchTransaction({
    required this.categoryId,
    required this.isExpense,
    required this.items,
  });

  @override
  List<Object?> get props => [categoryId, isExpense, items];
}
