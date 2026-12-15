import 'package:driver_boarding_app/app/app.dart';
import 'package:driver_boarding_app/app/router/app_router.dart';
import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import '../../../helpers/test_db.dart';
import '../../../helpers/fixture_http_adapter.dart';
import 'package:driver_boarding_app/features/manifest/presentation/cubit/manifest_cubit.dart';
import 'package:driver_boarding_app/features/manifest/presentation/cubit/manifest_state.dart';
import 'package:driver_boarding_app/features/manifest/presentation/navigation/manifest_navigation_event.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ManifestNavigationEvent.bind', () {
    test('maps ManifestState variants to ManifestNavigationEvent', () {
      final binder = ManifestNavigationEvent.bind();

      expect(binder.resolve(const ManifestInitial('')), isNull);

      expect(
        binder.resolve(const ManifestBoardingRequested('trip-42')),
        isA<NavigateToBoarding>().having((e) => e.tripId, 'tripId', 'trip-42'),
      );

      expect(
        binder.resolve(const ManifestStopDepartureRequested('trip-42')),
        isA<NavigateToStopDeparture>().having(
          (e) => e.tripId,
          'tripId',
          'trip-42',
        ),
      );

      expect(
        binder.resolve(const ManifestSyncQueueRequested('')),
        isA<NavigateToSyncQueue>(),
      );
    });
  });

  group('ManifestPage NavigationListener integration', () {
    setUp(() {
      configureDependencies(openDatabase: openTestDb);
      stubApiWithMockResponses();
    });

    tearDown(() async {
      await resetDependencies();
    });

    testWidgets('navigates to BoardingRoute when openBoarding is called', (
      tester,
    ) async {
      final router = AppRouter();
      await tester.pumpWidget(App(appRouter: router));
      await tester.pumpAndSettle();

      expect(find.text('Scan to board'), findsOneWidget);

      final cubit = tester.element(find.byType(Scaffold)).read<ManifestCubit>();
      cubit.openBoarding('trip-42');
      await tester.pumpAndSettle();

      expect(find.text('BoardingPage'), findsOneWidget);
    });

    testWidgets('navigates to SyncQueueRoute when openSyncQueue is called', (
      tester,
    ) async {
      final router = AppRouter();
      await tester.pumpWidget(App(appRouter: router));
      await tester.pumpAndSettle();

      final cubit = tester.element(find.byType(Scaffold)).read<ManifestCubit>();
      cubit.openSyncQueue();
      await tester.pumpAndSettle();

      expect(find.text('SyncQueuePage'), findsOneWidget);
    });

    testWidgets('navigates to StopDepartureRoute when openStopDeparture is called', (
      tester,
    ) async {
      final router = AppRouter();
      await tester.pumpWidget(App(appRouter: router));
      await tester.pumpAndSettle();

      final cubit = tester.element(find.byType(Scaffold)).read<ManifestCubit>();
      cubit.openStopDeparture('trip-42');
      await tester.pumpAndSettle();

      expect(find.text('StopDeparturePage'), findsOneWidget);
    });
  });
}
