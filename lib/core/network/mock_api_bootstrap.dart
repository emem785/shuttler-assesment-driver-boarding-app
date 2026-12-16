import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:mock_api_interceptor/mock_api_interceptor.dart';

import 'events_mock_interceptor.dart';

abstract final class MockApiBootstrap {
  static Future<Interceptor> createInterceptor({
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    final config = MockApiConfig();
    config.initialize(navigatorKey: navigatorKey);
    await config.loadRegistry();
    config.enableMockMode();
    return EventsMockInterceptor(MockApiInterceptor(config));
  }

  static Future<void> showToggle({
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    while (navigatorKey.currentState?.overlay == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    MockToggleOverlay.show();
  }
}
