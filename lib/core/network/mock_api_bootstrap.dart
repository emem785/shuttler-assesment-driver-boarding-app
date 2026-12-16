import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:mock_api_interceptor/mock_api_interceptor.dart';

import 'events_mock_interceptor.dart';

abstract final class MockApiBootstrap {
  static Future<void> install({
    required Dio dio,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    final config = MockApiConfig();
    config.initialize(navigatorKey: navigatorKey);
    await config.loadRegistry();
    config.enableMockMode();
    dio.interceptors.insert(
      0,
      EventsMockInterceptor(MockApiInterceptor(config)),
    );
  }

  static void showToggle() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MockToggleOverlay.show();
    });
  }
}
