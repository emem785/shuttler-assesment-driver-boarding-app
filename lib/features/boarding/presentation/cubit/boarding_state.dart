import 'package:equatable/equatable.dart';

import '../../domain/entities/boarding_entity.dart';

sealed class BoardingState extends Equatable {
  const BoardingState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class BoardingReady extends BoardingState {
  const BoardingReady({this.lastResult});

  final BoardedResult? lastResult;

  @override
  List<Object?> get props {
    return [lastResult];
  }
}

final class BoardingProcessing extends BoardingState {
  const BoardingProcessing();
}

final class BoardingOutcome extends BoardingState {
  const BoardingOutcome({required this.result});

  final BoardingLookupResult result;

  @override
  List<Object?> get props {
    return [result];
  }
}
