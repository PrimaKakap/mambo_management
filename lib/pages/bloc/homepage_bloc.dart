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
}