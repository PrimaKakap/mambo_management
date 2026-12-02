//lib/pages/record_transaction/bloc/record_transaction_event.dart
import 'package:equatable/equatable.dart';

abstract class RecordTransactionEvent extends Equatable {
  const RecordTransactionEvent();

  @override
  List<Object?> get props => [];
}

class AddTransactionEntry extends RecordTransactionEvent {}

class RemoveTransactionEntry extends RecordTransactionEvent {
  final int index;
  const RemoveTransactionEntry(this.index);

  @override
  List<Object?> get props => [index];
}

class EntryInputUpdated extends RecordTransactionEvent {}

class SubmitTransactionEntries extends RecordTransactionEvent {}