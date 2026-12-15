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
        (state) => NavigateToBoarding(tripId: state.tripId),
      )
      ..on<ManifestSyncQueueRequested>(
        (_) => const NavigateToSyncQueue(),
      );
  }
}

final class NavigateToBoarding extends ManifestNavigationEvent {
  const NavigateToBoarding({required this.tripId});

  final String tripId;

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.push(const BoardingRoute());
  }
}

final class NavigateToSyncQueue extends ManifestNavigationEvent {
  const NavigateToSyncQueue();

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.push(const SyncQueueRoute());
  }
}
