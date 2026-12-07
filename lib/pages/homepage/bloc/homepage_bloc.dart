import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/database/budget_dao.dart';
import '../../../data/database/transaction_dao.dart';
import '../../../data/models/transaction_category.dart';
import '../../../data/models/transaction_record.dart';
import 'homepage_event.dart';
import 'homepage_state.dart';

class HomepageBloc extends Bloc<HomepageEvent, HomepageState> {
  final TransactionDao _transactionDao;
  final BudgetDao _budgetDao;

  HomepageBloc({
    TransactionDao? transactionDao,
    BudgetDao? budgetDao,
  })  : _transactionDao = transactionDao ?? TransactionDao(),
        _budgetDao = budgetDao ?? BudgetDao(),
        super(HomepageState(
          selectedDate: DateTime.now(),
          pemasukan: 0,
          pengeluaran: 0,
        )) {
    on<LoadHomepageData>(_onLoadHomepageData);
    on<ChangeSelectedDate>(_onChangeSelectedDate);
    on<RecordBatchTransaction>(_onRecordBatchTransaction);
    on<UpdateInitialBalance>(_onUpdateInitialBalance);
  }

  Future<void> _syncTotalsForDate(
    DateTime date,
    Emitter<HomepageState> emit,
  ) async {
    final balanceInfo = await _budgetDao.getInitialBalance();
    final dailyRecords = await _transactionDao.getByDate(date);
    final cumulativeNet = await _transactionDao.getCumulativeNetUpToDate(date);

    final dailyIncome = dailyRecords
        .where((r) => r.type == TransactionType.income)
        .fold(0.0, (sum, r) => sum + r.amount);
    final dailyExpense = dailyRecords
        .where((r) => r.type == TransactionType.expense)
        .fold(0.0, (sum, r) => sum + r.amount);

    final remainingMoney = balanceInfo.initialBalance + cumulativeNet;

    emit(state.copyWith(
      selectedDate: date,
      initialBalance: balanceInfo.initialBalance,
      hasSetInitialBalance: balanceInfo.hasSetBalance,
      pemasukan: dailyIncome,
      pengeluaran: dailyExpense,
      uangTersisa: remainingMoney,
    ));
  }

  Future<void> _onLoadHomepageData(
    LoadHomepageData event,
    Emitter<HomepageState> emit,
  ) async {
    await _syncTotalsForDate(state.selectedDate, emit);
  }

  Future<void> _onChangeSelectedDate(
    ChangeSelectedDate event,
    Emitter<HomepageState> emit,
  ) async {
    final updatedDate = state.selectedDate.add(Duration(days: event.dayOffset));
    await _syncTotalsForDate(updatedDate, emit);
  }

  Future<void> _onRecordBatchTransaction(
    RecordBatchTransaction event,
    Emitter<HomepageState> emit,
  ) async {
    final now = DateTime.now();
    final recordsToSave = event.items
        .map(
          (item) => TransactionRecord(
            categoryId: event.categoryId,
            type: event.isExpense
                ? TransactionType.expense
                : TransactionType.income,
            title: item.name,
            amount: item.amount,
            createdAt: now,
          ),
        )
        .toList();

    await _transactionDao.insertBatch(recordsToSave);
    await _syncTotalsForDate(now, emit);
  }

  Future<void> _onUpdateInitialBalance(
    UpdateInitialBalance event,
    Emitter<HomepageState> emit,
  ) async {
    await _budgetDao.saveInitialBalance(event.amount);
    await _syncTotalsForDate(state.selectedDate, emit);
  }
}