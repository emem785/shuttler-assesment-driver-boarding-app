import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/navigation/navigation.dart';
import '../cubit/stop_departure_state.dart';

sealed class StopDepartureNavigationEvent extends NavigationEvent {
  const StopDepartureNavigationEvent();

  static StateNavigationBinder<StopDepartureState, StopDepartureNavigationEvent>
  bind() {
    return StateNavigationBinder<
        StopDepartureState,
        StopDepartureNavigationEvent
      >()
      ..on<StopDepartureCompleted>((_) => const ReturnToManifest())
      ..on<StopDepartureDismissed>((_) => const ReturnToManifest());
  }
}

final class ReturnToManifest extends StopDepartureNavigationEvent {
  const ReturnToManifest();

  @override
  Future<void> execute(BuildContext context) async {
    await context.router.maybePop();
  }
}
