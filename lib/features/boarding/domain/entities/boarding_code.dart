import 'package:equatable/equatable.dart';

class BoardingCode extends Equatable {
  const BoardingCode({required this.code, this.tripId});

  factory BoardingCode.parse(String raw) {
    final text = raw.trim();
    final match = _qrFormat.firstMatch(text);
    if (match == null) {
      return BoardingCode(code: text.toUpperCase());
    }
    return BoardingCode(
      tripId: match.group(1),
      code: match.group(2)!.toUpperCase(),
    );
  }

  static final _qrFormat = RegExp(r'^SHTL:([^:]+):([^:]+)$');

  final String code;
  final String? tripId;

  bool isForAnotherTrip(String currentTripId) {
    return tripId != null && tripId != currentTripId;
  }

  @override
  List<Object?> get props {
    return [code, tripId];
  }
}
