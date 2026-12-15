// mock_api_interceptor relies on package:flutter/material.dart's
// MaterialLocalizations and ScaffoldMessenger.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

class App extends StatelessWidget {
  App({super.key, AppRouter? appRouter})
    : _appRouter = appRouter ?? AppRouter();

  final AppRouter _appRouter;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Driver Boarding App',
      theme: AppTheme.light,
      routerConfig: _appRouter.config(),
      localizationsDelegates: const [
        flutter_material.DefaultMaterialLocalizations.delegate,
      ],
      builder: (context, child) {
        return flutter_material.ScaffoldMessenger(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
