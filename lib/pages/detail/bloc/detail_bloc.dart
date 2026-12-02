//lib/pages/detail/bloc/detail_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/database/transaction_dao.dart';
import 'detail_event.dart';
import 'detail_state.dart';

class DetailBloc extends Bloc<DetailEvent, DetailState> {
  final TransactionDao _transactionDao;

  DetailBloc({TransactionDao? transactionDao})
      : _transactionDao = transactionDao ?? TransactionDao(),
        super(DetailState(today: DateTime.now(), isLoading: true)) {
    on<LoadTodayDetail>(_onLoadTodayDetail);
  }

  Future<void> _onLoadTodayDetail(
    LoadTodayDetail event,
    Emitter<DetailState> emit,
  ) async {
    final now = DateTime.now();
    emit(state.copyWith(today: now, isLoading: true));
    final records = await _transactionDao.getByDate(now);
    emit(state.copyWith(today: now, records: records, isLoading: false));
  }
}