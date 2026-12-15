import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

class App extends StatelessWidget {
  App({super.key, AppRouter? appRouter}) : _appRouter = appRouter ?? AppRouter();

  final AppRouter _appRouter;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Driver Boarding App',
      theme: AppTheme.light,
      routerConfig: _appRouter.config(),
    );
  }
}
