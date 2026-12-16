import 'package:driver_boarding_app/app/app.dart';
import 'package:driver_boarding_app/app/router/app_router.dart';
import 'package:driver_boarding_app/core/di/dependency_registry.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_db.dart';
import 'helpers/fake_connectivity.dart';
import 'helpers/fixture_http_adapter.dart';

void main() {
  setUp(() {
    stubConnectivityPlugin();
    configureDependencies(openDatabase: openTestDb);
    stubApiWithMockResponses();
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('App pumps and displays the manifest screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(App());
    await tester.pumpAndSettle();

    expect(find.text('Scan to board'), findsOneWidget);
  });

  testWidgets('App provides flutter MaterialLocalizations for modal sheets', (
    WidgetTester tester,
  ) async {
    final appRouter = AppRouter();
    await tester.pumpWidget(App(appRouter: appRouter));
    await tester.pumpAndSettle();

    final navContext = appRouter.navigatorKey.currentContext!;
    flutter_material.showModalBottomSheet<void>(
      context: navContext,
      builder: (_) => const flutter_material.Text('Mock Sheet'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mock Sheet'), findsOneWidget);
  });

  test('AppRouter registers all 5 routes', () {
    final router = AppRouter();

    expect(router.routes.length, 5);
    expect(router.routeCollection.containsKey(ManifestRoute.name), isTrue);
    expect(router.routeCollection.containsKey(BoardingRoute.name), isTrue);
    expect(router.routeCollection.containsKey(StopDepartureRoute.name), isTrue);
    expect(router.routeCollection.containsKey(SyncQueueRoute.name), isTrue);
    expect(router.routeCollection.containsKey(DebugRoute.name), isTrue);
  });
}
