import 'package:driver_boarding_app/app/app.dart';
import 'package:driver_boarding_app/app/router/app_router.dart';
import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import 'package:driver_boarding_app/features/debug/presentation/pages/debug_page.dart';
import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/test_db.dart';
import '../../../helpers/fixture_http_adapter.dart';
import 'package:driver_boarding_app/features/manifest/presentation/cubit/manifest_cubit.dart';
import 'package:driver_boarding_app/features/manifest/presentation/cubit/manifest_state.dart';
import 'package:driver_boarding_app/features/manifest/presentation/navigation/manifest_navigation_event.dart';
import 'package:driver_boarding_app/features/sync/presentation/pages/sync_queue_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:driver_boarding_app/features/sync/domain/repositories/sync_repository.dart';
import '../../sync/presentation/fake_sync_repository.dart';

void main() {
  group('ManifestNavigationEvent.bind', () {
    test('maps ManifestState variants to ManifestNavigationEvent', () {
      final binder = ManifestNavigationEvent.bind();

      expect(binder.resolve(const ManifestInitial('')), isNull);

      expect(
        binder.resolve(
          const ManifestBoardingRequested(
            'trip-42',
            previous: ManifestInitial(''),
          ),
        ),
        isA<NavigateToBoarding>().having((e) => e.tripId, 'tripId', 'trip-42'),
      );

      expect(
        binder.resolve(
          const ManifestStopDepartureRequested(
            'trip-42',
            previous: ManifestInitial(''),
          ),
        ),
        isA<NavigateToStopDeparture>().having(
          (e) => e.tripId,
          'tripId',
          'trip-42',
        ),
      );

      expect(
        binder.resolve(
          const ManifestSyncQueueRequested('', previous: ManifestInitial('')),
        ),
        isA<NavigateToSyncQueue>(),
      );

      expect(
        binder.resolve(
          const ManifestDebugRequested('', previous: ManifestInitial('')),
        ),
        isA<NavigateToDebugPanel>(),
      );
    });
  });

  group('ManifestPage NavigationListener integration', () {
    setUp(() {
      stubConnectivityPlugin();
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

      expect(find.text('Board riders'), findsOneWidget);
    });

    testWidgets('navigates to SyncQueueRoute when openSyncQueue is called', (
      tester,
    ) async {
      GetIt.instance.unregister<SyncRepository>();
      GetIt.instance.registerSingleton<SyncRepository>(FakeSyncRepository());
      final router = AppRouter();
      await tester.pumpWidget(App(appRouter: router));
      await tester.pumpAndSettle();

      final cubit = tester.element(find.byType(Scaffold)).read<ManifestCubit>();
      cubit.openSyncQueue();
      await tester.pumpAndSettle();

      expect(find.byType(SyncQueuePage), findsOneWidget);
    });

    testWidgets('long-pressing the bus icon opens the debug panel', (
      tester,
    ) async {
      final router = AppRouter();
      await tester.pumpWidget(App(appRouter: router));
      await tester.pumpAndSettle();

      await tester.longPress(find.byIcon(Icons.directions_bus_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(DebugPage), findsOneWidget);
    });

    testWidgets('navigates to StopDepartureRoute when openStopDeparture is called', (
      tester,
    ) async {
      final router = AppRouter();
      await tester.pumpWidget(App(appRouter: router));
      await tester.pumpAndSettle();

      final cubit = tester.element(find.byType(Scaffold)).read<ManifestCubit>();
      cubit.openStopDeparture(cubit.state.tripId);
      await tester.pumpAndSettle();

      expect(find.text('Not leaving yet'), findsOneWidget);
    });
  });
}
