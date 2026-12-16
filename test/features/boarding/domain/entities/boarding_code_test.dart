import 'package:driver_boarding_app/features/boarding/domain/entities/boarding_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the trip and boarding code from a rider QR', () {
    final result = BoardingCode.parse('SHTL:trp_8F2K:K7M2QP');

    expect(result.tripId, 'trp_8F2K');
    expect(result.code, 'K7M2QP');
  });

  test('keeps the trip id case and uppercases only the boarding code', () {
    final result = BoardingCode.parse(' SHTL:trp_8f2K:k7m2qp ');

    expect(result.tripId, 'trp_8f2K');
    expect(result.code, 'K7M2QP');
  });

  test('treats bare text as a typed code without a trip', () {
    final result = BoardingCode.parse(' k7m2qp ');

    expect(result.tripId, isNull);
    expect(result.code, 'K7M2QP');
  });

  for (final raw in [
    'SHTL:trp_8F2K',
    'SHTL::K7M2QP',
    'SHTL:trp_8F2K:',
    'SHTL:trp_8F2K:K7M2QP:extra',
    'OTHER:trp_8F2K:K7M2QP',
  ]) {
    test('does not extract a boarding code from $raw', () {
      final result = BoardingCode.parse(raw);

      expect(result.tripId, isNull);
      expect(result.code, raw.toUpperCase());
    });
  }
}
