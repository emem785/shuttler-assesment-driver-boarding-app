import 'package:equatable/equatable.dart';

sealed class BoardingLookupResult extends Equatable {
  const BoardingLookupResult();
}

final class BoardedResult extends BoardingLookupResult {
  const BoardedResult({
    required this.firstName,
    required this.seat,
    required this.boardedAt,
  });

  final String firstName;
  final String seat;
  final DateTime boardedAt;

  @override
  List<Object?> get props {
    return [firstName, seat, boardedAt];
  }
}

final class AlreadyBoardedResult extends BoardingLookupResult {
  const AlreadyBoardedResult({
    required this.firstName,
    required this.seat,
  });

  final String firstName;
  final String seat;

  @override
  List<Object?> get props {
    return [firstName, seat];
  }
}

final class WrongTripResult extends BoardingLookupResult {
  const WrongTripResult();

  @override
  List<Object?> get props {
    return [];
  }
}

final class CancelledResult extends BoardingLookupResult {
  const CancelledResult({
    required this.firstName,
    required this.seat,
  });

  final String firstName;
  final String seat;

  @override
  List<Object?> get props {
    return [firstName, seat];
  }
}

final class NotFoundResult extends BoardingLookupResult {
  const NotFoundResult({required this.code});

  final String code;

  @override
  List<Object?> get props {
    return [code];
  }
}
