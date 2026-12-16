import 'package:driver_boarding_app/features/stop_departure/presentation/cubit/stop_departure_state.dart';
import 'package:driver_boarding_app/features/stop_departure/presentation/navigation/stop_departure_navigation_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StopDepartureNavigationEvent.bind', () {
    test('returns to the manifest when departure completes or is dismissed', () {
      final binder = StopDepartureNavigationEvent.bind();

      expect(
        binder.resolve(const StopDepartureCompleted()),
        isA<ReturnToManifest>(),
      );
      expect(
        binder.resolve(const StopDepartureDismissed()),
        isA<ReturnToManifest>(),
      );
    });

    test('does not navigate for screen states', () {
      final binder = StopDepartureNavigationEvent.bind();

      expect(binder.resolve(const StopDepartureInitial()), isNull);
      expect(binder.resolve(const StopDepartureLoadFailure('x')), isNull);
    });
  });
}
