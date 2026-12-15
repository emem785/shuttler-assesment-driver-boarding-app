import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../features/boarding/presentation/pages/boarding_page.dart';
import '../../features/debug/presentation/pages/debug_page.dart';
import '../../features/manifest/presentation/pages/manifest_page.dart';
import '../../features/stop_departure/presentation/pages/stop_departure_page.dart';
import '../../features/sync/presentation/pages/rejected_events_page.dart';
import '../../features/sync/presentation/pages/sync_queue_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes {
    return [
      AutoRoute(page: ManifestRoute.page, initial: true, path: '/'),
      AutoRoute(page: BoardingRoute.page, path: '/boarding'),
      AutoRoute(page: StopDepartureRoute.page, path: '/stop-departure'),
      AutoRoute(page: SyncQueueRoute.page, path: '/sync-queue'),
      AutoRoute(page: RejectedEventsRoute.page, path: '/rejected-events'),
      AutoRoute(page: DebugRoute.page, path: '/debug'),
    ];
  }
}
