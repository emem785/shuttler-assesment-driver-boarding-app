import 'package:equatable/equatable.dart';

sealed class DebugState extends Equatable {
  const DebugState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class DebugInitial extends DebugState {
  const DebugInitial();
}
