import 'package:driver_boarding_app/app/app.dart';
import 'package:driver_boarding_app/app/router/app_router.dart';
import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(configureDependencies);

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('App pumps and displays ManifestPage placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(App());
    await tester.pumpAndSettle();

    expect(find.text('ManifestPage'), findsOneWidget);
  });

  test('AppRouter registers all 6 placeholder routes', () {
    final router = AppRouter();

    expect(router.routes.length, 6);
    expect(router.routeCollection.containsKey(ManifestRoute.name), isTrue);
    expect(router.routeCollection.containsKey(BoardingRoute.name), isTrue);
    expect(router.routeCollection.containsKey(StopDepartureRoute.name), isTrue);
    expect(router.routeCollection.containsKey(SyncQueueRoute.name), isTrue);
    expect(
      router.routeCollection.containsKey(RejectedEventsRoute.name),
      isTrue,
    );
    expect(router.routeCollection.containsKey(DebugRoute.name), isTrue);
  });
}
