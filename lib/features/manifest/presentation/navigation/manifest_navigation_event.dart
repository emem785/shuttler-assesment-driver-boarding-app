import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/navigation/navigation.dart';
import '../cubit/manifest_state.dart';

sealed class ManifestNavigationEvent extends NavigationEvent {
  const ManifestNavigationEvent();

  static StateNavigationBinder<ManifestState, ManifestNavigationEvent> bind() {
    return StateNavigationBinder<ManifestState, ManifestNavigationEvent>()
      ..on<ManifestBoardingRequested>(
        (state) => NavigateToBoarding(
          tripId: state.tripId,
          stopName: state.stopName,
          boardedCount: state.boardedCount,
          totalCount: state.totalCount,
        ),
      )
      ..on<ManifestStopDepartureRequested>(
        (state) => NavigateToStopDeparture(tripId: state.tripId),
      )
      ..on<ManifestSyncQueueRequested>(
        (_) => const NavigateToSyncQueue(),
      )
      ..on<ManifestDebugRequested>(
        (_) => const NavigateToDebugPanel(),
      );
  }
}

final class NavigateToBoarding extends ManifestNavigationEvent {
  const NavigateToBoarding({
    required this.tripId,
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
  });

  final String tripId;
  final String stopName;
  final int boardedCount;
  final int totalCount;

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.push(BoardingRoute(
      tripId: tripId,
      stopName: stopName,
      boardedCount: boardedCount,
      totalCount: totalCount,
    ));
  }
}

final class NavigateToStopDeparture extends ManifestNavigationEvent {
  const NavigateToStopDeparture({required this.tripId});

  final String tripId;

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.push(StopDepartureRoute(tripId: tripId));
  }
}

final class NavigateToSyncQueue extends ManifestNavigationEvent {
  const NavigateToSyncQueue();

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.push(const SyncQueueRoute());
  }
}

final class NavigateToDebugPanel extends ManifestNavigationEvent {
  const NavigateToDebugPanel();

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.push(const DebugRoute());
  }
}
