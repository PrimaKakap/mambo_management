import 'package:equatable/equatable.dart';

class HomepageState extends Equatable {
  final DateTime selectedDate;
  final double initialBalance;
  final bool hasSetInitialBalance;
  final double pemasukan;
  final double pengeluaran;
  final double uangTersisa;
  final String characterAsset;

  const HomepageState({
    required this.selectedDate,
    this.initialBalance = 0.0,
    this.hasSetInitialBalance = true,
    required this.pemasukan,
    required this.pengeluaran,
    this.uangTersisa = 0.0,
    this.characterAsset = 'assets/character/mambo.png',
  });

  HomepageState copyWith({
    DateTime? selectedDate,
    double? initialBalance,
    bool? hasSetInitialBalance,
    double? pemasukan,
    double? pengeluaran,
    double? uangTersisa,
    String? characterAsset,
  }) {
    return HomepageState(
      selectedDate: selectedDate ?? this.selectedDate,
      initialBalance: initialBalance ?? this.initialBalance,
      hasSetInitialBalance: hasSetInitialBalance ?? this.hasSetInitialBalance,
      pemasukan: pemasukan ?? this.pemasukan,
      pengeluaran: pengeluaran ?? this.pengeluaran,
      uangTersisa: uangTersisa ?? this.uangTersisa,
      characterAsset: characterAsset ?? this.characterAsset,
    );
  }

  @override
  List<Object?> get props => [
        selectedDate,
        initialBalance,
        hasSetInitialBalance,
        pemasukan,
        pengeluaran,
        uangTersisa,
        characterAsset,
      ];
}