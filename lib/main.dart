import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/router/app_router.dart';
import 'core/di/dependency_registry.dart';
import 'core/di/locator.dart';
import 'core/network/dio_client.dart';
import 'core/network/mock_api_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appRouter = AppRouter();
  configureDependencies();


  runApp(App(appRouter: appRouter));
  setupMockingServer(appRouter);
}

Future<void> setupMockingServer(AppRouter appRouter) async {

  await Future.delayed(Duration(seconds: 2));

  if (kDebugMode) {
    await MockApiBootstrap.install(
      dio: Locator.get<DioClient>().dio,
      navigatorKey: appRouter.navigatorKey,
    );
  }

  if (kDebugMode) {
    MockApiBootstrap.showToggle();
  }
}
