import 'package:dio/dio.dart';

import 'simulated_connectivity.dart';

class SimulatedOfflineInterceptor extends Interceptor {
  SimulatedOfflineInterceptor(this._connectivity);

  final SimulatedConnectivity _connectivity;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_connectivity.isOnline) {
      handler.next(options);
      return;
    }
    handler.reject(
      DioException.connectionError(
        requestOptions: options,
        reason: 'Connection switched off in the debug panel',
      ),
      true,
    );
  }
}
