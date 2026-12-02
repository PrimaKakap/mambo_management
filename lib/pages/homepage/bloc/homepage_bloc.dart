//lib/pages/bloc/homepage_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'homepage_event.dart';
import 'homepage_state.dart';

class HomepageBloc extends Bloc<HomepageEvent, HomepageState> {
  HomepageBloc()
      : super(HomepageState(
          selectedDate: DateTime.now(),
          pemasukan: 0,
          pengeluaran: 0,
        )) {
    on<LoadHomepageData>(_onLoadHomepageData);
    on<ChangeSelectedDate>(_onChangeSelectedDate);
    on<RecordBatchTransaction>(_onRecordBatchTransaction);
  }

  void _onLoadHomepageData(
    LoadHomepageData event,
    Emitter<HomepageState> emit,
  ) {
    emit(state.copyWith(
      pemasukan: 0,
      pengeluaran: 0,
    ));
  }

  void _onChangeSelectedDate(
    ChangeSelectedDate event,
    Emitter<HomepageState> emit,
  ) {
    final updatedDate = state.selectedDate.add(Duration(days: event.dayOffset));
    emit(state.copyWith(selectedDate: updatedDate));
  }

  void _onRecordBatchTransaction(
    RecordBatchTransaction event,
    Emitter<HomepageState> emit,
  ) {
    if (event.isExpense) {
      emit(state.copyWith(pengeluaran: state.pengeluaran + event.totalAmount));
    } else {
      emit(state.copyWith(pemasukan: state.pemasukan + event.totalAmount));
    }
  }
}