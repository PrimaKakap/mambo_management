//lib/pages/detail/bloc/detail_state.dart
import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_record.dart';

class DetailState extends Equatable {
  final DateTime today;
  final List<TransactionRecord> records;
  final bool isLoading;

  const DetailState({
    required this.today,
    this.records = const [],
    this.isLoading = false,
  });

  double get totalPemasukan => records
      .where((r) => r.type.name == 'income')
      .fold(0.0, (sum, r) => sum + r.amount);

  double get totalPengeluaran => records
      .where((r) => r.type.name == 'expense')
      .fold(0.0, (sum, r) => sum + r.amount);

  double get selisih => (totalPemasukan - totalPengeluaran).abs();

  DetailState copyWith({
    DateTime? today,
    List<TransactionRecord>? records,
    bool? isLoading,
  }) {
    return DetailState(
      today: today ?? this.today,
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [today, records, isLoading];
}