//lib/pages/detail/bloc/detail_event.dart
import 'package:equatable/equatable.dart';

abstract class DetailEvent extends Equatable {
  const DetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodayDetail extends DetailEvent {}