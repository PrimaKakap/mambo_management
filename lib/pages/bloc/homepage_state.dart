//lib/pages/bloc/homepage_state.dart
import 'package:equatable/equatable.dart';

class HomepageState extends Equatable {
  final DateTime selectedDate;
  final double pemasukan;
  final double pengeluaran;
  final String characterAsset;

  const HomepageState({
    required this.selectedDate,
    required this.pemasukan,
    required this.pengeluaran,
    this.characterAsset = 'assets/character/mambo.png',
  });

  // Logika perhitungan selisih otomatis
  double get uangTersisa => pemasukan - pengeluaran;

  HomepageState copyWith({
    DateTime? selectedDate,
    double? pemasukan,
    double? pengeluaran,
    String? characterAsset,
  }) {
    return HomepageState(
      selectedDate: selectedDate ?? this.selectedDate,
      pemasukan: pemasukan ?? this.pemasukan,
      pengeluaran: pengeluaran ?? this.pengeluaran,
      characterAsset: characterAsset ?? this.characterAsset,
    );
  }

  @override
  List<Object?> get props => [selectedDate, pemasukan, pengeluaran, characterAsset];
}