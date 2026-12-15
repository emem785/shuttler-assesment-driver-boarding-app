import 'package:equatable/equatable.dart';

sealed class BoardingState extends Equatable {
  const BoardingState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class BoardingInitial extends BoardingState {
  const BoardingInitial();
}
