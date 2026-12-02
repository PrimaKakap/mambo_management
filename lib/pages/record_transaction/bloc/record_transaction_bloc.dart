//lib/pages/record_transaction/bloc/record_transaction_bloc.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/transaction_category.dart';
import '../../../data/models/transaction_entry_draft.dart';
import 'record_transaction_event.dart';
import 'record_transaction_state.dart';

class RecordTransactionBloc
    extends Bloc<RecordTransactionEvent, RecordTransactionState> {
  RecordTransactionBloc({required TransactionCategoryItem category})
      : super(
          RecordTransactionState(
            category: category,
            entries: [
              TransactionEntryDraft(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
              ),
            ],
          ),
        ) {
    on<AddTransactionEntry>(_onAddEntry);
    on<RemoveTransactionEntry>(_onRemoveEntry);
    on<EntryInputUpdated>(_onInputUpdated);
    on<SubmitTransactionEntries>(_onSubmitEntries);
  }

  ({bool isValid, FocusNode? invalidFocus}) _validateEntries() {
    TransactionEntryDraft? firstInvalid;
    bool focusOnName = true;

    for (final entry in state.entries) {
      final valid = entry.validate();
      if (!valid && firstInvalid == null) {
        firstInvalid = entry;
        focusOnName = entry.nameError != null;
      }
    }

    if (firstInvalid != null) {
      return (
        isValid: false,
        invalidFocus:
            focusOnName ? firstInvalid.nameFocus : firstInvalid.amountFocus,
      );
    }
    return (isValid: true, invalidFocus: null);
  }

  void _onAddEntry(
    AddTransactionEntry event,
    Emitter<RecordTransactionState> emit,
  ) {
    final check = _validateEntries();
    if (!check.isValid) {
      emit(
        state.copyWith(
          warningMessage:
              'Lengkapi Nama dan Nominal pada kartu sebelumnya terlebih dahulu.',
          targetFocus: check.invalidFocus,
        ),
      );
      return;
    }

    final newEntry = TransactionEntryDraft(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
    );
    final updatedList = List<TransactionEntryDraft>.from(state.entries)
      ..add(newEntry);

    emit(
      state.copyWith(
        entries: updatedList,
        targetFocus: newEntry.nameFocus,
        shouldScrollToBottom: true,
      ),
    );
  }

  void _onRemoveEntry(
    RemoveTransactionEntry event,
    Emitter<RecordTransactionState> emit,
  ) {
    if (state.entries.length <= 1) return;

    final updatedList = List<TransactionEntryDraft>.from(state.entries);
    final removed = updatedList.removeAt(event.index);
    removed.dispose();

    emit(state.copyWith(entries: updatedList));
  }

  void _onInputUpdated(
    EntryInputUpdated event,
    Emitter<RecordTransactionState> emit,
  ) {
    emit(state.copyWith());
  }

  void _onSubmitEntries(
    SubmitTransactionEntries event,
    Emitter<RecordTransactionState> emit,
  ) {
    final check = _validateEntries();
    if (!check.isValid) {
      emit(
        state.copyWith(
          warningMessage:
              'Harap isi semua kolom pencatatan sebelum menyimpan.',
          targetFocus: check.invalidFocus,
        ),
      );
      return;
    }

    final items = state.entries
        .map((e) => (name: e.nameController.text.trim(), amount: e.parsedAmount))
        .toList();

    emit(
      state.copyWith(
        submittedResult: RecordedBatchResult(
          category: state.category,
          items: items,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    for (final entry in state.entries) {
      entry.dispose();
    }
    return super.close();
  }
}