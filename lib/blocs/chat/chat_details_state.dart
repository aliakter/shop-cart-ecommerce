import 'package:equatable/equatable.dart';

abstract class ChatDetailsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CategoryInitial extends ChatDetailsState {}

class QuantityState extends ChatDetailsState {
  final Map<int, int> quantities;

  QuantityState({required this.quantities});

  @override
  List<Object?> get props => [quantities];
}
