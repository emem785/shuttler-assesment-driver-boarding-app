import 'package:equatable/equatable.dart';

sealed class StopDepartureState extends Equatable {
  const StopDepartureState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class StopDepartureInitial extends StopDepartureState {
  const StopDepartureInitial();
}
