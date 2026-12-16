import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/router/app_router.dart';
import 'core/di/dependency_registry.dart';
import 'core/network/mock_api_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appRouter = AppRouter();
  final mockInterceptor = await MockApiBootstrap.createInterceptor(
    navigatorKey: appRouter.navigatorKey,
  );
  configureDependencies(mockInterceptor: mockInterceptor);

  runApp(App(appRouter: appRouter));
  await MockApiBootstrap.showToggle(navigatorKey: appRouter.navigatorKey);
}
